aws_region = "us-west-2"
project_name = "noortask6"

vpc_cidr = "10.0.0.0/16"

public_subnet_cidrs  = ["10.0.1.0/24", "10.0.2.0/24"]
private_subnet_cidrs = ["10.0.11.0/24", "10.0.12.0/24"]

tags = {
  Project = "noortask6"
  Owner   = "noor"
}

ecs_instance_type = "t3.micro"
ecs_desired_capacity = 2
ecs_min_size = 1
ecs_max_size = 3
key_name = "noor-key"