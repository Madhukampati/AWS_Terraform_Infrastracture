##using variables and pass the values 


# variable "cidr_block" {
#     default = "10.0.0.0/16"
# }

# variable "subnet_cidr" {
#     default = "10.0.1.0/24"
# }

# variable "subnet_availability_zone" {
#     default = "ap-south-1a"

# }



##variable decalre the values and in terraform.tf vars asaign the values

variable "cidr_block" {}
variable "public_subnet_cidr" {}
variable "private_subnet_cidr" {}
variable "public_subnet_az" {}
