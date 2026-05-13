locals {
  environment = terraform.workspace == "default" ? "test" : terraform.workspace

  aws_account_id_map = {
    "test" : 1234567890,
    "stage" : 1234567890,
    "prod" : 1234567890,
  }

  # aws_account_id = lookup(local., environment)
  vpc_tags = {
    "Name" : "${var.cluster-name}-node",
    "kubernetes.io/cluster/${var.cluster-name}" : "shared"
  }
  sg_tags = {
    "Name" : "${var.cluster-name}-worker",
    "kubernetes.io/cluster/${var.cluster-name}" : "owned"
  }
}