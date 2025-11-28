resource "aws_cloudwatch_log_group" "ecs" {
  name              = "/ecs/${var.project_name}-nginx"
  retention_in_days = 30

  tags = merge(var.tags, {
    Name = "${var.project_name}-log-group"
  })
}
