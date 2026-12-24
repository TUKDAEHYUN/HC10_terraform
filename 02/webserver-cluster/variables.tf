variable "aws_region" {
  default = "us-east-2"
}

variable "mySG_TG_tag" {
  default = {
    Name = "mySG_TG"
  }
}

variable "http_port" {
  default = 80
}

variable "mySG_TG_80_tag" {
  default = {
    Name = "Allow 80/tcp"
  }
}

variable "mySG_TG_All_tag" {
  default = {
    Name = "Allow All"
  }
}

variable "myLT_instance_type" {
  default = "t3.micro"
}

variable "myASG_min" {
  default = 2
}

variable "myASG_max" {
  default = 2
}
