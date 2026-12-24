output "myinstance_public_ip" {
  description = "myinstance Public IP"
  value       = aws_instance.myinstance.public_ip
}