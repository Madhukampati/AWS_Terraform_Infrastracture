output "vpc_id" {
  value = aws_vpc.IAC-VPC.id
}

output "subnet_id" {
  value = aws_subnet.IAC-subnet.id

}

output "igw_id" {
  value = aws_internet_gateway.IAC-IGW.id
}

output "route_table_id" {
  value = aws_route_table.IAC-RT.id
}

output "security_group_id" {
  value = aws_security_group.IAC-SG.id

}

output "ec2_public_ips" {
  value = aws_instance.IAC-EC2[*].public_ip
}

output "ec2_instance_ids" {
  value = aws_instance.IAC-EC2[*].id
}

output "aws_s3_bucket_id" {
  value = aws_s3_bucket.IAC-S3-bucket.id
}

output "aws_s3_bucket_versioning" {
  value = aws_s3_bucket_versioning.IAC_Bucket_versioning.id

}



//Local values
output "Project_Name" {
  value = local.common_tags.project_name
}

# terraform workspace new dev
output "current_workspace" {
  value = terraform.workspace
}