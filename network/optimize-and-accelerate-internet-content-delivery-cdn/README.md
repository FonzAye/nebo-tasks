# Task 15: Content delivery network (CloudFront + S3 OAC)

Serves static content from a private S3 bucket through AWS CloudFront using Origin Access Control (OAC), HTTPS redirection, and a custom caching policy. Validates private origin blocking, `Miss -> Hit` caching, latency improvement, and cache invalidation on content updates.

## Build, run, and verify

```bash
export AWS_PROFILE=support-agent AWS_REGION=eu-central-1
export TF_DATA_DIR=~/.local/share/nebo-state/p4-15
terraform init
terraform validate
terraform apply -state="$TF_DATA_DIR.tfstate"
# Upload v1, test Miss -> Hit, upload v2, invalidate, confirm v2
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

## Caching and invalidation

- **Caching strategy:** Custom cache policy (`nebo-p4-15-cache-policy`) sets `min_ttl = 0`, `default_ttl = 300`, `max_ttl = 3600` with gzip and Brotli compression enabled.
- **Invalidation:** After updating `index.html` in S3, `aws cloudfront create-invalidation --distribution-id <id> --paths "/index.html"` forces edge caches to fetch the new object version.
