from flask import jsonify
from app import app
from app import db
from app.models import Menu

@app.route('/')
def home():
    return jsonify({ "status": "ok" })

@app.route('/health')
def health():
    count = Menu.query.count()
    return jsonify({ "status": "ok", "menu_items": count }), 200

@app.route('/menu/<int:item_id>')
def menu_item(item_id):
    if item_id <= 0:
        return jsonify({ "error": "Invalid item id." }), 400
    item = db.session.get(Menu, item_id)
    if not item:
        return jsonify({ "error": "Item not found." }), 404
    return jsonify({ "id": item.id, "name": item.name }), 200

@app.route('/menu/search')
def menu_search():
    from flask import request
    q = (request.args.get('q') or '').strip()
    if not q:
        return jsonify({ "error": "Query parameter q is required." }), 400
    if len(q) > 64:
        return jsonify({ "error": "Query too long." }), 400
    escaped = q.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    matches = Menu.query.filter(Menu.name.ilike(f"%{escaped}%", escape="\\")).all()
    if not matches:
        return jsonify({ "items": [], "count": 0 }), 404
    results = [{ "id": m.id, "name": m.name } for m in matches]
    return jsonify({ "items": results, "count": len(results) }), 200

@app.route('/menu')
def menu():
    today = Menu.query.first()
    if today:
        body = { "today_special": today.name }
        status = 200
    else:
        body = { "error": "Sorry, the service is not available today." }
        status = 404
    return jsonify(body), status