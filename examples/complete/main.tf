# ------------------------------------------------------------------------------
# Resources
# ------------------------------------------------------------------------------

locals {
  region          = "ca-central-1"
  name            = "helm-addons"
  environment     = "test"
  cluster_version = "1.36"
  vpc_cidr        = "10.0.0.0/16"
  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  tags = {
    Name        = local.name
    Environment = local.environment
    GithubRepo  = "terraform-helm-eks-addons"
    GithubOrg   = "clouddrove"
  }
}

################################################################################
## ADDON MODULE CALL
################################################################################

module "addons" {
  source = "../../"

  depends_on       = [module.eks]
  eks_cluster_name = module.eks.cluster_name

  # -- Enable Addons
  metrics_server                 = false
  cluster_autoscaler             = false
  aws_load_balancer_controller   = false
  aws_node_termination_handler   = false
  aws_efs_csi_driver             = false
  aws_ebs_csi_driver             = false
  kube_state_metrics             = false
  karpenter                      = true # -- Set to `false` or comment line to Uninstall Karpenter if installed using terraform.
  calico_tigera                  = false
  new_relic                      = false
  kubeclarity                    = false
  ingress_nginx                  = false
  fluent_bit                     = false
  velero                         = false
  keda                           = false
  certification_manager          = false
  loki                           = false
  jaeger                         = false
  filebeat                       = false
  reloader                       = false
  external_dns                   = false
  redis                          = false
  prometheus                     = false
  prometheus_cloudwatch_exporter = false
  aws_xray                       = false

  # Kube Prometheus Stack
  kube_prometheus_stack               = false # Requires aws_ebs_csi_driver
  kube_prometheus_stack_helm_config   = { values = [file("./config/kube-prometheus-stack/override-kube-prometheus-stack.yaml")] }
  kube_prometheus_stack_extra_configs = var.kube_prometheus_stack_extra_configs
  kube_prometheus_stack_manifests = {
    kube_prometheus_stack_virtualservice_file_path = [
      "./config/kube-prometheus-stack/grafana-virtualservice.yaml",
      "./config/kube-prometheus-stack/prometheus-virtualservice.yaml"
    ]
  }

  # Grafana Deployment
  grafana               = false
  grafana_helm_config   = { values = [file("./config/grafana/override-grafana.yaml")] }
  grafana_manifests     = var.grafana_manifests
  grafana_extra_configs = var.grafana_extra_configs

  # -- External Secrets
  external_secrets               = false
  external_secrets_helm_config   = { values = [file("./config/external-secret/override-values.yaml")] }
  external_secrets_extra_configs = var.external_secrets_extra_configs
  external_secrets_manifests = {
    external_secrets_secret_store_file_path = ["./config/external-secret/secret-store.yaml"]
    external_secrets_file_path              = ["./config/external-secret/external-secret.yaml"]
  }

  # -- Addons with mandatory variable
  istio_ingress   = false
  istio_manifests = var.istio_manifests
  kiali_server    = false
  kiali_manifests = var.kiali_manifests

  # -- Path of override-values.yaml file
  metrics_server_helm_config                     = { values = [file("./config/override-metrics-server.yaml")] }
  cluster_autoscaler_helm_config                 = { values = [file("./config/override-cluster-autoscaler.yaml")] }
  karpenter_helm_config                          = { values = [file("./config/karpenter/override-karpenter.yaml")] }
  aws_load_balancer_controller_helm_config       = { values = [file("./config/override-aws-load-balancer-controller.yaml")] }
  aws_node_termination_handler_helm_config       = { values = [file("./config/override-aws-node-termination-handler.yaml")] }
  aws_efs_csi_driver_helm_config                 = { values = [file("./config/override-aws-efs-csi-driver.yaml")] }
  aws_ebs_csi_driver_helm_config                 = { values = [file("./config/override-aws-ebs-csi-driver.yaml")] }
  calico_tigera_helm_config                      = { values = [file("./config/calico-tigera-values.yaml")] }
  istio_ingress_helm_config                      = { values = [file("./config/istio/override-values.yaml")] }
  kiali_server_helm_config                       = { values = [file("./config/kiali/override-values.yaml")] }
  ingress_nginx_helm_config                      = { values = [file("./config/override-ingress-nginx.yaml")] }
  kubeclarity_helm_config                        = { values = [file("./config/override-kubeclarity.yaml")] }
  fluent_bit_helm_config                         = { values = [file("./config/override-fluent-bit.yaml")] }
  velero_helm_config                             = { values = [file("./config/override-velero.yaml")] }
  new_relic_helm_config                          = { values = [file("./config/override-new-relic.yaml")] }
  kube_state_metrics_helm_config                 = { values = [file("./config/override-kube-state-matrics.yaml")] }
  keda_helm_config                               = { values = [file("./config/keda/override-keda.yaml")] }
  certification_manager_helm_config              = { values = [file("./config/override-certification-manager.yaml")] }
  loki_helm_config                               = { values = [file("./config/override-loki.yaml")] }
  jaeger_helm_config                             = { values = [file("./config/override-jaeger.yaml")] }
  filebeat_helm_config                           = { values = [file("./config/override-filebeat.yaml")] }
  reloader_helm_config                           = { values = [file("./config/reloader/override-reloader.yaml")] }
  external_dns_helm_config                       = { values = [file("./config/override-external-dns.yaml")] }
  redis_helm_config                              = { values = [file("./config/override-redis.yaml")] }
  actions_runner_controller_helm_config          = { values = [file("./config/override-actions-runner-controller.yaml")] }
  prometheus_helm_config                         = { values = [file("./config/override-prometheus.yaml")] }
  prometheus_cloudwatch_exporter_helm_config     = { values = [file("./config/prometheus-cloudwatch-exporter/override-prometheus-cloudwatch-exporter-controller.yaml")] }
  prometheus_cloudwatch_exporter_secret_manifest = file("./config/prometheus-cloudwatch-exporter/secret.yaml") # Uncomment this to use Secret Based Authentication and Update Secret manifest with real credentials
  aws_xray_helm_config                           = { values = [file("./config/aws_xray-values.yaml")] }

  # -- Override Helm Release attributes
  metrics_server_extra_configs               = var.metrics_server_extra_configs
  cluster_autoscaler_extra_configs           = var.cluster_autoscaler_extra_configs
  aws_load_balancer_controller_extra_configs = var.aws_load_balancer_controller_extra_configs
  aws_node_termination_handler_extra_configs = var.aws_node_termination_handler_extra_configs
  aws_efs_csi_driver_extra_configs           = var.aws_efs_csi_driver_extra_configs
  aws_ebs_csi_driver_extra_configs           = var.aws_ebs_csi_driver_extra_configs
  calico_tigera_extra_configs                = var.calico_tigera_extra_configs
  istio_ingress_extra_configs = {
    name             = "istio-ingress"
    namespace        = "istio-system"
    create_namespace = true
    istiod = {
      values = [file("./config/istio/istiod_override.yaml")]
    }
    istio_base = {
      values = [file("./config/istio/istio_base_override.yaml")]
    }
  }
  kiali_server_extra_configs                   = var.kiali_server_extra_configs
  ingress_nginx_extra_configs                  = var.ingress_nginx_extra_configs
  kubeclarity_extra_configs                    = var.kubeclarity_extra_configs
  fluent_bit_extra_configs                     = var.fluent_bit_extra_configs
  velero_extra_configs                         = var.velero_extra_configs
  new_relic_extra_configs                      = var.new_relic_extra_configs
  kube_state_metrics_extra_configs             = var.kube_state_metrics_extra_configs
  keda_extra_configs                           = var.keda_extra_configs
  certification_manager_extra_configs          = var.certification_manager_extra_configs
  loki_extra_configs                           = var.loki_extra_configs
  jaeger_extra_configs                         = var.jaeger_extra_configs
  filebeat_extra_configs                       = var.filebeat_extra_configs
  reloader_extra_configs                       = var.reloader_extra_configs
  external_dns_extra_configs                   = var.external_dns_extra_configs
  redis_extra_configs                          = var.redis_extra_configs
  prometheus_extra_configs                     = var.prometheus_extra_configs
  prometheus_cloudwatch_exporter_extra_configs = var.prometheus_cloudwatch_exporter_extra_configs
  aws_xray_extra_configs                       = var.aws_xray_extra_configs

  actions_runner_controller = false
  actions_runner_controller_extra_configs = {
    namespace              = "actions-runner-system"
    create_namespace       = true
    github_pat_token       = "ghp_EK6XXXXXxxxxxxxx"
    runner_deployment_yaml = "./config/actions-runner-controller/runner-deployment.yaml"
  }

  # -- Custom IAM Policy Json for Addon's ServiceAccount
  cluster_autoscaler_iampolicy_json_content = file("./custom-iam-policies/cluster-autoscaler.json")
  external_secrets_iampolicy_json_content   = file("./custom-iam-policies/external-secrets.json")

  karpenter_extra_configs = {
    eks_nodegroup_iam_role_arn = "arn:aws:iam::${data.aws_caller_identity.account.account_id}:role/${module.eks.cluster_name}-node_group"
    ec2_nodeclass_yaml         = file("./config/karpenter/ec2nodeclass.yaml")
    nodepool_yaml              = file("./config/karpenter/nodepool.yaml")
  }
}

#---------------------------------------------------------------------------
# PRIVATE ISTIO INGRESS EXAMPLE
#---------------------------------------------------------------------------
module "addons-internal" {
  source = "../../"

  depends_on       = [module.eks]
  eks_cluster_name = module.eks.cluster_name

  istio_ingress               = false
  istio_manifests             = var.istio_manifests_internal
  istio_ingress_extra_configs = var.istio_ingress_extra_configs_internal
}

##-----------------------------------------------------------------------------
## NETWORKING & EKS MODULE CALL
##-----------------------------------------------------------------------------
module "vpc" {
  source  = "clouddrove/vpc/aws"
  version = "2.0.5"

  name        = "${local.name}-vpc"
  environment = local.environment
  cidr_block  = local.vpc_cidr
}

module "subnets" {
  source  = "clouddrove/subnet/aws"
  version = "2.0.3"

  name                = "${local.name}-subnet"
  environment         = local.environment
  nat_gateway_enabled = true
  single_nat_gateway  = true
  availability_zones  = ["${local.region}b", "${local.region}d"]
  vpc_id              = module.vpc.vpc_id
  type                = "public-private"
  igw_id              = module.vpc.igw_id
  cidr_block          = module.vpc.vpc_cidr_block
  ipv6_cidr_block     = module.vpc.ipv6_cidr_block
  enable_ipv6         = false

  public_inbound_acl_rules = [
    {
      rule_number = 100
      rule_action = "allow"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_block  = "0.0.0.0/0"
    },
    {
      rule_number     = 101
      rule_action     = "allow"
      from_port       = 0
      to_port         = 0
      protocol        = "-1"
      ipv6_cidr_block = "::/0"
    }
  ]
  public_outbound_acl_rules = [
    {
      rule_number = 100
      rule_action = "allow"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_block  = "0.0.0.0/0"
    },
    {
      rule_number     = 101
      rule_action     = "allow"
      from_port       = 0
      to_port         = 0
      protocol        = "-1"
      ipv6_cidr_block = "::/0"
    }
  ]
  private_inbound_acl_rules = [
    {
      rule_number = 100
      rule_action = "allow"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_block  = "0.0.0.0/0"
    },
    {
      rule_number     = 101
      rule_action     = "allow"
      from_port       = 0
      to_port         = 0
      protocol        = "-1"
      ipv6_cidr_block = "::/0"
    }
  ]
  private_outbound_acl_rules = [
    {
      rule_number = 100
      rule_action = "allow"
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_block  = "0.0.0.0/0"
    },
    {
      rule_number     = 101
      rule_action     = "allow"
      from_port       = 0
      to_port         = 0
      protocol        = "-1"
      ipv6_cidr_block = "::/0"
    }
  ]
  extra_public_tags = {
    "kubernetes.io/cluster/${module.eks.cluster_name}" = "owned"
    "kubernetes.io/role/elb"                           = "1"
  }
  extra_private_tags = {
    "kubernetes.io/cluster/${module.eks.cluster_name}" = "owned"
    "kubernetes.io/role/internal-elb"                  = "1"
    "karpenter.sh/discovery"                           = "${module.eks.cluster_name}"
  }
}

module "http_https" {
  source  = "clouddrove/security-group/aws"
  version = "2.0.3"

  name        = "${local.name}-http-https"
  environment = local.environment
  vpc_id      = module.vpc.vpc_id
  new_sg_ingress_rules = [{
    key         = 1
    from_port   = 80
    ip_protocol = "tcp"
    to_port     = 80
    cidr_ipv4   = local.vpc_cidr
    description = "Allow http traffic."
    },
    {
      key         = 2
      from_port   = 443
      ip_protocol = "tcp"
      to_port     = 443
      cidr_ipv4   = local.vpc_cidr
      description = "Allow https traffic."
  }]
  new_sg_egress_rules = [{
    key         = 1
    from_port   = 0
    ip_protocol = "-1"
    to_port     = 0
    cidr_ipv4   = "0.0.0.0/0"
    description = "Allow all traffic."
    },
    {
      key         = 2
      from_port   = 0
      ip_protocol = "-1"
      to_port     = 0
      cidr_ipv6   = "::/0"
      description = "Allow all traffic."
  }]
  tags = {
    "karpenter.sh/discovery" = "${module.eks.cluster_name}"
  }
}

module "eks" {
  source  = "clouddrove/eks/aws"
  version = "1.4.8"
  enabled = true

  name        = local.name
  environment = local.environment

  # EKS
  kubernetes_version     = local.cluster_version
  endpoint_public_access = true

  vpc_id                            = module.vpc.vpc_id
  subnet_ids                        = module.subnets.private_subnet_id
  eks_additional_security_group_ids = [module.http_https.security_group_id]
  allowed_cidr_blocks               = [local.vpc_cidr]

  # AWS Managed Node Group
  # Default Values for all Node Groups
  managed_node_group_defaults = {
    subnet_ids = module.subnets.private_subnet_id
    tags = {
      "kubernetes.io/cluster/${module.eks.cluster_name}" = "owned"
      "k8s.io/cluster/${module.eks.cluster_name}"        = "owned"
    }
    block_device_mappings = {
      xvda = {
        device_name = "/dev/xvda"
        ebs = {
          volume_size = 50
          volume_type = "gp3"
          iops        = 3000
          throughput  = 150
        }
      }
    }
  }
  managed_node_group = {
    critical = {
      name                 = "critical"
      capacity_type        = "ON_DEMAND"
      min_size             = 1
      max_size             = 2
      desired_size         = 1
      force_update_version = true
      instance_types       = ["t3.medium"]
    }
  }
  apply_config_map_aws_auth = false
  map_additional_iam_users = [
    {
      userarn  = "arn:aws:iam::123456789012:user/hello@clouddrove.com"
      username = "hello@clouddrove.com"
      groups   = ["system:masters"]
    }
  ]
}
