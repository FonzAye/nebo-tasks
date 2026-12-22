output "rds_identifier" {
  value = aws_db_instance.pg.identifier
}

output "rds_endpoint" {
  value = aws_db_instance.pg.address
}

output "rds_secret_arn" {
  value = aws_db_instance.pg.master_user_secret[0].secret_arn
}

output "bastion_id" {
  value = aws_instance.bastion.id
}

output "db_sg_id" {
  value = aws_security_group.rds.id
}
