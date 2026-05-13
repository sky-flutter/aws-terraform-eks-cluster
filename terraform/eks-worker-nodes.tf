
# IAM role for worker node
resource "aws_iam_role" "worker_node_main" {
  name = "${var.cluster-name}-node"

  assume_role_policy = <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ec2.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
POLICY
}

resource "aws_iam_role_policy_attachment" "worker_node_main-AmazonEKSWorkerNodePolicy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
  role       = aws_iam_role.worker_node_main.name
}

resource "aws_iam_role_policy_attachment" "worker_node_main-AmazonEKS_CNI_Policy" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
  role       = aws_iam_role.worker_node_main.name
}

resource "aws_iam_role_policy_attachment" "worker_node_main-AmazonEC2ContainerRegistryReadOnly" {
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryReadOnly"
  role       = aws_iam_role.worker_node_main.name
}

# resource "aws_iam_instance_profile" "worker_node_main" {
#   name = "${var.cluster-name}-instance-profile"
#   role = aws_iam_role.worker_node_main.name
# }

# # Security group(SG) for worker node
# resource "aws_security_group" "worker_node_main" {
#   name        = "${var.cluster-name}-node"
#   description = "Security group for all nodes in the cluster"
#   vpc_id      = aws_vpc.main.id

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = local.sg_tags
# }

# resource "aws_security_group_rule" "worker_node_ingress_self" {
#   description              = "Allow node to communicate with each other"
#   type                     = "ingress"
#   from_port                = 0
#   to_port                  = 65535
#   protocol                 = "-1"
#   security_group_id        = aws_security_group.worker_node_main.id
#   source_security_group_id = aws_security_group.main.id
# }


# resource "aws_security_group_rule" "worker_node_ingress_cluster_https" {
#   description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
#   from_port                = 443
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.worker_node_main.id
#   source_security_group_id = aws_security_group.main.id
#   to_port                  = 443
#   type                     = "ingress"
# }

# resource "aws_security_group_rule" "worker_node_ingress_cluster_others" {
#   description              = "Allow worker Kubelets and pods to receive communication from the cluster control plane"
#   from_port                = 1025
#   protocol                 = "tcp"
#   security_group_id        = aws_security_group.worker_node_main.id
#   source_security_group_id = aws_security_group.main.id
#   to_port                  = 65535
#   type                     = "ingress"
# }



resource "aws_eks_node_group" "example" {
  cluster_name    = aws_eks_cluster.eks_cluster.name
  node_group_name = "worker-demo"
  node_role_arn   = aws_iam_role.worker_node_main.arn
  subnet_ids      = aws_subnet.main[*].id

  scaling_config {
    desired_size = 1
    max_size     = 1
    min_size     = 1
  }

  # Ensure that IAM Role permissions are created before and deleted after EKS Node Group handling.
  # Otherwise, EKS will not be able to properly delete EC2 Instances and Elastic Network Interfaces.
  depends_on = [
    aws_iam_role_policy_attachment.worker_node_main-AmazonEKSWorkerNodePolicy,
    aws_iam_role_policy_attachment.worker_node_main-AmazonEKS_CNI_Policy,
    aws_iam_role_policy_attachment.worker_node_main-AmazonEC2ContainerRegistryReadOnly,
  ]
}