
output "aws_region" {
  description = "AWS deployment region"
  value       = data.aws_region.current.region
}

output "aws_caller_arn" {
  description = "Authenticated AWS identity"
  value       = data.aws_caller_identity.current.arn
}

