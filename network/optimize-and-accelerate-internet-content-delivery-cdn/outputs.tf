output "bucket_name" {
  value = aws_s3_bucket.origin.id
}

output "distribution_id" {
  value = aws_cloudfront_distribution.cdn.id
}

output "domain_name" {
  value = aws_cloudfront_distribution.cdn.domain_name
}

output "s3_regional_domain" {
  value = aws_s3_bucket.origin.bucket_regional_domain_name
}

output "cache_policy_id" {
  value = aws_cloudfront_cache_policy.static.id
}
