variable "vpc_id" {
  type = string
}

variable "pri_subnet_ids" {
  type = list(string)
}

variable "db_password" {
  default = "soldesk1."
}

variable "myWEBSG_id" {
    type = string
}