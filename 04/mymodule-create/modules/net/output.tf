output "vpc_id" {
    value = aws_vpc.myVPC.id
}

output "subnet_id" {
    value = aws_subnet.myPubSN.id
}