output "vpc_id" {
    description = "VPC ID"
    value = aws_vpc.myVPC.id
}

output "vpc_azs" {
    description = "Used Availability Zones"
    value = [
        data.aws_availability_zones.available.names[0],
        data.aws_availability_zones.available.names[1]
    ]
}

output "public_subnet_ids" {
    description = "Public Subnet IDs"
    value = [
        aws_subnet.myPubSN1.id,
        aws_subnet.myPubSN2.id
    ]
}

output "private_subnet_ids" {
    description = "Private Subnet IDs"
    value = [
        aws_subnet.myPriSN1.id,
        aws_subnet.myPriSN2.id
    ]
}