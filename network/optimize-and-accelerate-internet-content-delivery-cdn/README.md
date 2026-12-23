# Task 15: Content delivery network (CloudFront + S3 OAC)

Serves static content from a private S3 bucket through AWS CloudFront using Origin Access Control (OAC), HTTPS redirection, and a custom caching policy. Validates private origin blocking, `Miss -> Hit` caching, latency improvement, and cache invalidation on content updates.

## Architecture

Client -> CloudFront distribution (`*.cloudfront.net`, `PriceClass_100`, `redirect-to-https`) -> Origin Access Control (OAC) -> private S3 origin bucket (public access blocked, direct S3 requests return `403`).

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p4-15
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
DIST_ID="$(terraform output -state="$TF_DATA_DIR.tfstate" -raw distribution_id)"
DOMAIN="$(terraform output -state="$TF_DATA_DIR.tfstate" -raw domain_name)"
BUCKET="$(terraform output -state="$TF_DATA_DIR.tfstate" -raw bucket_name)"
aws s3 cp index-v1.html "s3://${BUCKET}/index.html"
curl -sI "https://${DOMAIN}/index.html" | grep -iE 'x-cache|x-amz-cf-pop'
curl -sI "https://${DOMAIN}/index.html" | grep -iE 'x-cache|x-amz-cf-pop'
aws s3 cp index-v2.html "s3://${BUCKET}/index.html"
aws cloudfront create-invalidation --distribution-id "$DIST_ID" --paths "/index.html"
curl -sI "https://${DOMAIN}/index.html" | grep -iE 'x-cache|x-amz-cf-pop'
```

## Cleanup

```bash
terraform destroy -state="$TF_DATA_DIR.tfstate"
```

## Outcome Artifacts checklist

- CDN distribution configuration: [main.tf](main.tf), [evidence/cloudfront-config.png](evidence/cloudfront-config.png)
- Origin configuration details: [main.tf](main.tf), [evidence/origin-oac.png](evidence/origin-oac.png)
- Custom domain and SSL certificate setup: [main.tf](main.tf) (uses default CloudFront HTTPS certificate `*.cloudfront.net` because no registered custom domain exists in this lab account)
- Caching policy configurations: [main.tf](main.tf), [evidence/cache-policy.png](evidence/cache-policy.png)
- Cache behavior rules: [main.tf](main.tf), [evidence/cloudfront-config.png](evidence/cloudfront-config.png)
- Performance comparison (origin vs CDN response times): [evidence/cache-and-invalidation.png](evidence/cache-and-invalidation.png)
- Cache hit ratio metrics: [evidence/cache-and-invalidation.png](evidence/cache-and-invalidation.png) (live `x-cache: Miss`/`Hit` headers and TTFB timings)
- Testing from multiple geographic locations: [evidence/cache-and-invalidation.png](evidence/cache-and-invalidation.png) (documented single-host test; CloudFront edge `x-amz-cf-pop` shown)
- Short README documenting: CDN architecture, caching strategy, invalidation procedures, and performance optimization: this file

## Caching, performance, and lab scope

- **Caching strategy:** Custom cache policy (`nebo-p4-15-cache-policy`) sets `min_ttl = 0`, `default_ttl = 300`, `max_ttl = 3600` with gzip and Brotli compression enabled.
- **Performance optimization:** Compression reduces transfer size, and cached edge hits (`x-cache: Hit from cloudfront`) avoid origin round-trips (measured `v2` Miss `0.067s` -> Hit `0.041s` from a single host).
- **Invalidation:** After updating `index.html` in S3, `aws cloudfront create-invalidation --distribution-id <id> --paths "/index.html"` forces edge caches to fetch the new object version.
- **Lab scope:** Uses the default CloudFront certificate (no custom domain/ACM), `PriceClass_100` (NA/Europe edges), default viewer TLS policy, and no CloudFront access logging or multi-region hit-ratio (>70%) benchmark.
