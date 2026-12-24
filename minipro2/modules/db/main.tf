# DB 서브넷 그룹
resource "aws_db_subnet_group" "myAuroraSubnet" {
  name = "my-aurora-subnet"

  subnet_ids = var.pri_subnet_ids

  tags = {
    Name = "myAuroraSubnet"
  }
}

# DB SG 설정
resource "aws_security_group" "myDBSG" {
  name        = "myDBSG"
  description = "Allow MySQL from Web EC2"
  vpc_id      = var.vpc_id

  tags = {
    Name = "myDBSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "myDBSG_3306_in" {
  security_group_id            = aws_security_group.myDBSG.id
  referenced_security_group_id = var.myWEBSG_id

  ip_protocol = "tcp"
  from_port   = 3306
  to_port     = 3306
}


# Aurora 클러스터
resource "aws_rds_cluster" "myAurora" {
  cluster_identifier = "my-aurora-cluster"

  engine         = "aurora-mysql"
  engine_version = "8.0.mysql_aurora.3.08.0"

  database_name   = "mydb"
  master_username = "admin"
  master_password = var.db_password

  db_subnet_group_name = aws_db_subnet_group.myAuroraSubnet.name

  vpc_security_group_ids = [aws_security_group.myDBSG.id]

  skip_final_snapshot = true
}

# Aurora 인스턴스
resource "aws_rds_cluster_instance" "myAuroraWriter" {
  identifier         = "my-aurora-writer"
  cluster_identifier = aws_rds_cluster.myAurora.id

  instance_class = "db.t4g.medium"
  engine         = aws_rds_cluster.myAurora.engine
}

resource "aws_rds_cluster_instance" "myAuroraReader" {
  identifier         = "my-aurora-reader"
  cluster_identifier = aws_rds_cluster.myAurora.id

  instance_class = "db.t4g.medium"
  engine         = aws_rds_cluster.myAurora.engine
}