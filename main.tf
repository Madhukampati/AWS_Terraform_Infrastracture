
#Create aws VPC
resource "aws_vpc" "IAC-VPC" {
  cidr_block = var.cidr_block

  tags = merge(local.common_tags, {

    Name = "Terraform-VPC"
  })
}

#Create public Subnet
resource "aws_subnet" "IAC-subnet" {
  vpc_id            = aws_vpc.IAC-VPC.id
  cidr_block        = var.public_subnet_cidr[0]
  availability_zone = var.public_subnet_az[0]

  tags = {
    Name = "Terraform-public-subnet"
  }
}

resource "aws_subnet" "IAC-Private-subnet" {
  vpc_id            = aws_vpc.IAC-VPC.id
  cidr_block        = var.private_subnet_cidr
  availability_zone = "ap-south-1b"

  tags = {
    Name = "IAC-private-subnet"
  }

}

#Creating Internet gateway
resource "aws_internet_gateway" "IAC-IGW" {
  vpc_id = aws_vpc.IAC-VPC.id

  tags = {
    Name = "Terraform-IGW"
  }
}

#creating Route table
resource "aws_route_table" "IAC-RT" {
  vpc_id = aws_vpc.IAC-VPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.IAC-IGW.id
  }
  tags = {
    Name = "Terraform-RT"
  }

}

#Creating Subnet association
resource "aws_route_table_association" "IAC-subnet-association" {
  subnet_id      = aws_subnet.IAC-subnet.id
  route_table_id = aws_route_table.IAC-RT.id

}

resource "aws_security_group" "IAC-SG" {
  name   = "Terraform-sg"
  vpc_id = aws_vpc.IAC-VPC.id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]

  }

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "Terraform-sg"
  }
}

resource "aws_instance" "IAC-EC2" {
  count = 3

  # for_each           =         {   
  #   dev = "t2.micro"
  #   stage = "t2.small"
  #   prod = "t2.medium"
  # }
  # ami           = data.aws_ami.amazon_linux.id
  ami       = data.aws_ami.ubuntu.id
  instance_type = "t3.small"
  # instance_type               = local.instance_type
  # instance_type               = each.value
  subnet_id                   = aws_subnet.IAC-subnet.id
  vpc_security_group_ids      = [aws_security_group.IAC-SG.id]
  associate_public_ip_address = true
  key_name                    = "mumbai"

  # lifecycle {
  #   replace_triggered_by = [
  #     aws_security_group.IAC-SG
  #   ]

  # }
  user_data = file("${path.module}/user-data.sh")

  # tags = merge(local.common_tags, {
  #   Name = "webserver"
  # Name = "Terraform-Ec2-${count.index + 1}"
  # Name = "Terraform-Ec2-${each.key}"
  # })

  tags = {
    # Name = "Terraform-Ec2-"
    # Name = local.swarm_nodes[count.index]
     Name = local.K8s_node[count.index]
    # Role = count.index < 2 ? "Manager" : "Worker"
    # Name = "Terraform-Ec2-${count.index + 1}"
  }
}


# resource "aws_instance" "IAC-EC2-Jenkins" {

#   ami       = data.aws_ami.ubuntu.id
#   instance_type = "t3.small"
#   subnet_id                   = aws_subnet.IAC-subnet.id
#   vpc_security_group_ids      = [aws_security_group.IAC-SG.id]
#   associate_public_ip_address = true
#   key_name                    = "mumbai"

#   user_data = file("${path.module}/user-data.sh")

#   tags = {
#     Name = "Terraform-Ec2_Jenkins"
#   }
# }






resource "aws_s3_bucket" "IAC-S3-bucket" {
  bucket = "s3-bucket-terraform-iacs"

  tags = {
    Name = "S3-bucket-Terraform"
  }

}

resource "aws_s3_bucket_versioning" "IAC_Bucket_versioning" {
  bucket = aws_s3_bucket.IAC-S3-bucket.id

  versioning_configuration {
    status = "Enabled"
  }

}
