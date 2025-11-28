
# ECS CLUSTER

resource "aws_ecs_cluster" "this" {
  name = "${var.project_name}-cluster"

  tags = merge(var.tags, {
    Name = "${var.project_name}-cluster"
  })
}


# ECS-OPTIMIZED AMI FROM SSM

data "aws_ssm_parameter" "ecs_ami" {
  name = "/aws/service/ecs/optimized-ami/amazon-linux-2/recommended"
}

locals {
  ecs_ami = jsondecode(data.aws_ssm_parameter.ecs_ami.value).image_id
}


# LAUNCH TEMPLATE FOR ECS CONTAINER INSTANCES

resource "aws_launch_template" "ecs_lt" {
  name_prefix   = "${var.project_name}-ecs-lt-"
  image_id      = local.ecs_ami
  instance_type = var.instance_type
  key_name      = var.key_name

  iam_instance_profile {
    name = var.ecs_instance_profile_name
  }

  vpc_security_group_ids = [var.ecs_sg_id]

  user_data = base64encode(<<-EOF
    #!/bin/bash
    echo "ECS_CLUSTER=${aws_ecs_cluster.this.name}" >> /etc/ecs/ecs.config
  EOF
  )

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.tags, {
      Name = "${var.project_name}-ecs-instance"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = var.tags
  }

  lifecycle {
    create_before_destroy = true
  }
}


# AUTO SCALING GROUP FOR ECS INSTANCES

resource "aws_autoscaling_group" "ecs_asg" {
  name                      = "${var.project_name}-ecs-asg"
  min_size                  = var.min_size
  max_size                  = var.max_size
  desired_capacity          = var.desired_capacity
  vpc_zone_identifier       = var.private_subnet_ids
  health_check_type         = "EC2"
  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.ecs_lt.id
    version = "$Latest"
  }

  tag {
    key                 = "Name"
    value               = "${var.project_name}-ecs-instance"
    propagate_at_launch = true
  }

  lifecycle {
    create_before_destroy = true
  }
}
