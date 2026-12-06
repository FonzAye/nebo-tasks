import atexit
import json
import os
import sys
import tempfile
import unittest

# Set test DB URI before importing app so SQLAlchemy binds to the temp file
_TMP_DIR = tempfile.TemporaryDirectory()
atexit.register(_TMP_DIR.cleanup)
_TEST_DB = os.path.join(_TMP_DIR.name, 'test.db')
os.environ['DATABASE_URL'] = os.environ.get('TEST_DATABASE_URL') or ('sqlite:///' + _TEST_DB)

# Add parent directory to path for import
sys.path.append(os.path.join(os.path.dirname(os.path.realpath(__file__)), os.pardir))

from app import app, db
from app.models import Menu


class BasicTests(unittest.TestCase):

    def setUp(self):
        if not os.environ.get('TEST_DATABASE_URL'):
            self.assertIn(_TMP_DIR.name, str(db.engine.url))
        self.app = app.test_client()
        self.ctx = app.app_context()
        self.ctx.push()
        db.drop_all()
        db.create_all()

    def tearDown(self):
        db.session.remove()
        self.ctx.pop()

    def test_home(self):
        response = self.app.get('/', follow_redirects=True)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.mimetype, 'application/json')
        body = json.loads(response.data)
        self.assertEqual(body['status'], 'ok')

    def test_menu_empty(self):
        response = self.app.get('/menu', follow_redirects=True)
        self.assertEqual(response.status_code, 404)

    def test_menu_item(self):
        test_name = "test"
        test_item = Menu(name=test_name)
        db.session.add(test_item)
        db.session.commit()
        response = self.app.get('/menu', follow_redirects=True)
        self.assertEqual(response.status_code, 200)
        self.assertEqual(response.mimetype, 'application/json')
        body = json.loads(response.data)
        self.assertTrue('today_special' in body)
        self.assertEqual(body['today_special'], test_name)

    def test_health(self):
        response = self.app.get('/health', follow_redirects=True)
        self.assertEqual(response.status_code, 200)
        body = json.loads(response.data)
        self.assertEqual(body['status'], 'ok')
        self.assertEqual(body['menu_items'], 0)

    def test_menu_item_lookup_and_search(self):
        item = Menu(name="Baked potatoes")
        db.session.add(item)
        db.session.commit()
        self.assertEqual(self.app.get('/menu/0').status_code, 400)
        self.assertEqual(self.app.get('/menu/999').status_code, 404)
        res = self.app.get(f'/menu/{item.id}')
        self.assertEqual(res.status_code, 200)
        self.assertEqual(json.loads(res.data)['name'], 'Baked potatoes')
        self.assertEqual(self.app.get('/menu/search').status_code, 400)
        self.assertEqual(self.app.get('/menu/search?q=' + 'x' * 65).status_code, 400)
        self.assertEqual(self.app.get('/menu/search?q=missing').status_code, 404)
        self.assertEqual(self.app.get('/menu/search?q=%').status_code, 404)
        sres = self.app.get('/menu/search?q=potato')
        self.assertEqual(sres.status_code, 200)
        self.assertEqual(json.loads(sres.data)['count'], 1)

if __name__ == "__main__":
    unittest.main()
