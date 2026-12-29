module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "~> 21.0"

  name               = var.cluster_name
  kubernetes_version = var.kubernetes_version

  vpc_id     = module.vpc.vpc_id
  subnet_ids = module.vpc.public_subnets

  # API server: reachable from your IP, and privately from inside the VPC
  endpoint_public_access       = true
  endpoint_public_access_cidrs = [var.my_ip]
  endpoint_private_access      = true

  enable_cluster_creator_admin_permissions = true

  # switched off to keep the demo cheap
  create_kms_key              = false
  encryption_config           = null
  create_cloudwatch_log_group = false
  enabled_log_types           = []

  addons = {
    vpc-cni    = { before_compute = true }
    kube-proxy = {}
    coredns    = {}
  }

  eks_managed_node_groups = {
    default = {
      instance_types = [var.node_instance_type]
      min_size       = 2
      max_size       = 2
      desired_size   = 2
    }
  }

  security_group_additional_rules = {
    jenkins_api = {
      description              = "Jenkins to the API server"
      type                     = "ingress"
      protocol                 = "tcp"
      from_port                = 443
      to_port                  = 443
      source_security_group_id = aws_security_group.jenkins.id
    }
  }

  node_security_group_additional_rules = {
    app = {
      description = "Website, from your IP only"
      type        = "ingress"
      protocol    = "tcp"
      from_port   = 31000
      to_port     = 31000
      cidr_blocks = [var.my_ip]
    }
  }

  # Jenkins may deploy inside the wanderlust namespace only
  access_entries = {
    jenkins = {
      principal_arn = aws_iam_role.jenkins.arn
      policy_associations = {
        edit = {
          policy_arn = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSEditPolicy"
          access_scope = {
            type       = "namespace"
            namespaces = ["wanderlust"]
          }
        }
      }
    }
  }
}
