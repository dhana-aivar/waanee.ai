# Data source: find NLB security group by EKS cluster tag
data "aws_security_groups" "nlb_sg" {
  filter {
    name   = "tag:elbv2.k8s.aws/cluster"
    values = [var.cluster_name]
  }

  filter {
    name   = "vpc-id"
    values = [data.terraform_remote_state.vpc.outputs.vpc_id]
  }

  depends_on = [module.eks]
}

# Rule 1: UDP 30060 from NLB SG
resource "aws_security_group_rule" "udp_30060_from_nlb" {
  type                     = "ingress"
  description              = "Allow UDP 30060 from NLB SG (LiveKit RTC)"
  from_port                = 30060
  to_port                  = 30060
  protocol                 = "udp"
  source_security_group_id = tolist(data.aws_security_groups.nlb_sg.ids)[0]
  security_group_id        = module.eks.cluster_security_group_id

  depends_on = [module.eks, data.aws_security_groups.nlb_sg]
}

# Rule 2: TCP 8443-30060 from NLB SG
resource "aws_security_group_rule" "tcp_8443_30060_from_nlb" {
  type                     = "ingress"
  description              = "Allow TCP 8443-30060 from NLB SG (LiveKit + EKS API)"
  from_port                = 8443
  to_port                  = 30060
  protocol                 = "tcp"
  source_security_group_id = tolist(data.aws_security_groups.nlb_sg.ids)[0]
  security_group_id        = module.eks.cluster_security_group_id

  depends_on = [module.eks, data.aws_security_groups.nlb_sg]
}

# Rule 3: All traffic from VPC CIDR
resource "aws_security_group_rule" "all_from_vpc_cidr" {
  type              = "ingress"
  description       = "Allow all traffic from VPC CIDR ${data.terraform_remote_state.vpc.outputs.vpc_cidr_block}"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = [data.terraform_remote_state.vpc.outputs.vpc_cidr_block]
  security_group_id = module.eks.cluster_security_group_id

  depends_on = [module.eks]
}

# Rule 4: All traffic self-referencing
resource "aws_security_group_rule" "all_self" {
  type              = "ingress"
  description       = "Allow all traffic from same security group (self)"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  self              = true
  security_group_id = module.eks.cluster_security_group_id

  depends_on = [module.eks]
}

# Outbound: All traffic
resource "aws_security_group_rule" "all_egress" {
  type              = "egress"
  description       = "Allow all outbound traffic"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  cidr_blocks       = ["0.0.0.0/0"]
  security_group_id = module.eks.cluster_security_group_id

  depends_on = [module.eks]
}
