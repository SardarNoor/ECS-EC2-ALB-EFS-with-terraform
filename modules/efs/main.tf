
# EFS FILE SYSTEM

resource "aws_efs_file_system" "this" {
  creation_token = "${var.project_name}-efs"

  encrypted = true

  performance_mode = "generalPurpose"
  throughput_mode  = "bursting"

  tags = merge(var.tags, {
    Name = "${var.project_name}-efs"
  })
}


# EFS MOUNT TARGETS (one per AZ)

resource "aws_efs_mount_target" "mt" {
  count = length(var.private_subnet_ids)

  file_system_id  = aws_efs_file_system.this.id
  subnet_id       = var.private_subnet_ids[count.index]
  security_groups = [var.efs_sg_id]
}


# EFS ACCESS POINT

resource "aws_efs_access_point" "this" {
  file_system_id = aws_efs_file_system.this.id

  root_directory {
    path = "/data"

    creation_info {
      owner_gid   = 1000
      owner_uid   = 1000
      permissions = "755"
    }
  }

  tags = merge(var.tags, {
    Name = "${var.project_name}-efs-ap"
  })
}
