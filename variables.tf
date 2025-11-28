variable "aws_region" {
  description = "AWS region"
  type        = string
  
}

variable "project_name" {
  description = "Project name prefix"
  type        = string
  
}

variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
  
}

variable "public_subnet_cidrs" {
  description = "List of public subnet CIDRs"
  type        = list(string)
  
}

variable "private_subnet_cidrs" {
  description = "List of private subnet CIDRs"
  type        = list(string)
  
}

variable "tags" {
  description = "Common tags"
  type        = map(string)

  }
variable "ecs_instance_type" {
  description = "Instance type for ECS container instances"
  type        = string

}

variable "ecs_desired_capacity" {
  description = "Desired number of ECS container instances"
  type        = number

}

variable "ecs_min_size" {
  description = "Min number of ECS container instances"
  type        = number

}

variable "ecs_max_size" {
  description = "Max number of ECS container instances"
  type        = number

}

variable "key_name" {
  description = "Existing EC2 key pair name for SSH"
  type        = string
}

