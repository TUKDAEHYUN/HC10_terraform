provider "aws" {
    region = var.main_region
}

module "mynet" {
    source = "${path.root}/modules/net"
}

module "myec2" {
    source = "${path.root}/modules/ec2"

    vpc_id = module.mynet.vpc_id
    subnet_id = module.mynet.subnet_id
    
}