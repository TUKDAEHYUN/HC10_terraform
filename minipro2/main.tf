provider "aws" {
  region = "ap-northeast-2"
}

module "myNetwork" {
  source = "${path.root}/modules/network"
}

module "myASG" {
    source = "${path.root}/modules/asg"

    vpc_id = module.myNetwork.vpc_id
    azs = module.myNetwork.vpc_azs
    pub_subnet_ids = module.myNetwork.public_subnet_ids
    pri_subnet_ids = module.myNetwork.private_subnet_ids
    db_endpoint = module.myDB.aurora_endpoint
    db_password = module.myDB.db_password
}

module "myDB" {
    source = "${path.root}/modules/db"

    vpc_id = module.myNetwork.vpc_id
    pri_subnet_ids = module.myNetwork.private_subnet_ids
    myWEBSG_id = module.myASG.myWEBSG_id
}