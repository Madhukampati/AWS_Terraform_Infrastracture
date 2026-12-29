
locals {
  common_tags = {
    project_name = "AWS-DevOps"
    environment  = "Development"
    owner        = "Terraform"
    vpc_name     = "Terraform-VPC"
  }
}


locals {
  instance_types = {
    dev  = "t2.micro"
    test = "t2.small"
    prod = "t2.medium"
  }

  instance_type = lookup(
    local.instance_types,
    terraform.workspace,
    "t2.micro"
  )
}


# locals {
#   swarm_nodes = [
#     "swarm-manager-1",
#     "swarm-manager-2",
#     "swarm-worker-1",
#     "swarm-worker-2"
#   ]
# }

locals {
  K8s_node = [
    "master-node",
    "worker-node-1",
    "worker-node-2",
  ]
}