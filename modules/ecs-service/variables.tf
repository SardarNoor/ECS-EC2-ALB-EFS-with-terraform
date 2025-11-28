variable "project_name" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "ecs_task_execution_role_arn" {
  type = string
}

variable "ecs_task_role_arn" {
  type = string
}

variable "image" {
  type = string
}

variable "log_group_name" {
  type = string
}

variable "target_group_arn" {
  type = string
}

variable "efs_file_system_id" {
  type = string
}

variable "efs_access_point_id" {
  type = string
}

variable "tags" {
  type = map(string)
}
