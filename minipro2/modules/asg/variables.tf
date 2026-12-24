variable "vpc_id" {
  type = string
}

variable "azs" {
  type = list(string)
}

variable "pub_subnet_ids" {
  type = list(string)
}

variable "pri_subnet_ids" {
  type = list(string)
}

variable "db_endpoint" {
  type = string
}

variable "db_password" {
  type = string
}
