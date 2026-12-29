variable "region" {
  default = "ap-northeast-3"
}

variable "cluster_name" {
  default = "wanderlust"
}

variable "kubernetes_version" {
  default = "1.36"
}

variable "my_ip" {
  description = "Your public IP with /32, for example 49.36.10.20/32"
  type        = string
  validation {
    condition     = can(cidrhost(var.my_ip, 0)) && endswith(var.my_ip, "/32")
    error_message = "my_ip must look like 49.36.10.20/32"
  }
}

variable "node_instance_type" {
  default = "t3.small"
}

variable "jenkins_instance_type" {
  default = "t3.small"
}

variable "repo_url" {
  default = "https://github.com/yashhole76/Wanderlust-on-AWS-EKS-Terraform-Jenkins-.git"
}
