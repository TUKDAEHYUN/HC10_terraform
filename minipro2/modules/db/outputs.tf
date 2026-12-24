output "aurora_endpoint" {
  value = aws_rds_cluster.myAurora.endpoint
}

output "db_password" {
    value = var.db_password
}