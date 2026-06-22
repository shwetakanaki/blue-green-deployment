module "network" {
  source               = "./modules/network"
  project_name         = var.project_name
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  azs                  = var.azs
}

module "security" {
  source               = "./modules/security"
  project_name         = var.project_name
  vpc_id               = module.network.vpc_id
  alb_ingress_cidr     = "0.0.0.0/0"
  jenkins_ingress_cidr = var.jenkins_ingress_cidr
}

module "iam" {
  source       = "./modules/iam"
  project_name = var.project_name
}

module "alb" {
  source         = "./modules/alb"
  project_name   = var.project_name
  vpc_id         = module.network.vpc_id
  public_subnets = module.network.public_subnets
  alb_sg_id      = module.security.alb_sg_id
}

module "compute" {
  source                = "./modules/compute"
  project_name          = var.project_name
  ami_id                = var.app_ami_id
  instance_type         = var.instance_type
  private_subnets       = module.network.private_subnets
  app_sg_id             = module.security.app_sg_id
  instance_profile_name = module.iam.app_instance_profile_name
  key_name              = var.key_name
  blue_target_group_arn = module.alb.blue_target_group_arn
  green_target_group_arn= module.alb.green_target_group_arn
  min_size              = var.min_size
  max_size              = var.max_size
  desired_capacity_blue = var.desired_capacity_blue
  desired_capacity_green= var.desired_capacity_green
}

module "s3" {
  source               = "./modules/s3"
  artifact_bucket_name = var.artifact_bucket_name
}

module "jenkins" {
  count                 = var.create_jenkins_server ? 1 : 0
  source                = "./modules/jenkins"
  project_name          = var.project_name
  ami_id                = var.jenkins_ami_id
  instance_type         = var.jenkins_instance_type
  subnet_id             = module.network.public_subnets[0]
  jenkins_sg_id         = module.security.jenkins_sg_id
  instance_profile_name = module.iam.jenkins_instance_profile_name
  key_name              = var.key_name
}


output "alb_dns_name" { value = module.alb.alb_dns_name }
output "listener_arn" { value = module.alb.listener_arn }
output "blue_target_group_arn" { value = module.alb.blue_target_group_arn }
output "green_target_group_arn" { value = module.alb.green_target_group_arn }
output "blue_asg_name" { value = module.compute.blue_asg_name }
output "green_asg_name" { value = module.compute.green_asg_name }
output "artifact_bucket_name" { value = module.s3.bucket_name }
output "jenkins_public_ip" { value = try(module.jenkins[0].public_ip, null) }
