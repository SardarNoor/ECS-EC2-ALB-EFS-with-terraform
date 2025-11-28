locals {
  name_prefix = var.project_name
  tags        = var.tags
}

module "vpc" {
  source = "./modules/vpc"

  project_name        = var.project_name
  vpc_cidr            = var.vpc_cidr
  public_subnet_cidrs = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs

  tags = local.tags
}
module "security_groups" {
  source = "./modules/security-groups"

  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  tags         = local.tags
}
module "iam" {
  source       = "./modules/iam"
  project_name = var.project_name
  tags         = local.tags
}
module "ecs_cluster" {
  source = "./modules/ecs-cluster"

  project_name             = var.project_name
  private_subnet_ids       = module.vpc.private_subnet_ids
  ecs_sg_id                = module.security_groups.ecs_sg_id
  ecs_instance_profile_name = module.iam.ecs_instance_profile_name

  instance_type    = var.ecs_instance_type
  desired_capacity = var.ecs_desired_capacity
  min_size         = var.ecs_min_size
  max_size         = var.ecs_max_size
  key_name         = var.key_name

  tags = local.tags
}
module "efs" {
  source = "./modules/efs"

  project_name        = var.project_name
  private_subnet_ids  = module.vpc.private_subnet_ids
  efs_sg_id           = module.security_groups.efs_sg_id
  tags                = local.tags
}
module "cloudwatch" {
  source       = "./modules/cloudwatch"
  project_name = var.project_name
  tags         = local.tags
}
module "alb" {
  source            = "./modules/alb"
  project_name      = var.project_name
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
  vpc_id            = module.vpc.vpc_id
  tags              = local.tags
}
module "ecs_service" {
  source = "./modules/ecs-service"

  project_name                 = var.project_name
  cluster_name                 = module.ecs_cluster.cluster_name
  ecs_task_execution_role_arn  = module.iam.ecs_task_execution_role_arn
  ecs_task_role_arn            = module.iam.ecs_task_role_arn

  image = "nginx:trixie-perl"

  log_group_name    = module.cloudwatch.log_group_name
  target_group_arn  = module.alb.target_group_arn

  efs_file_system_id  = module.efs.file_system_id
  efs_access_point_id = module.efs.access_point_id

  tags = local.tags
}
