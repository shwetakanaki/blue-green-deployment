locals {
  user_data = <<-EOF
#!/bin/bash
yum update -y
yum install -y java-17-amazon-corretto awscli amazon-ssm-agent
systemctl enable amazon-ssm-agent
systemctl start amazon-ssm-agent
useradd -m appuser || true
mkdir -p /opt/app
chown -R appuser:appuser /opt/app
cat >/etc/systemd/system/demo-app.service <<SERVICE
[Unit]
Description=Demo Spring Boot App
After=network.target
[Service]
User=appuser
WorkingDirectory=/opt/app
ExecStart=/usr/bin/java -jar /opt/app/app.jar
SuccessExitStatus=143
Restart=always
RestartSec=5
[Install]
WantedBy=multi-user.target
SERVICE
systemctl daemon-reload
EOF
}
resource "aws_launch_template" "blue" {
  name_prefix   = "${var.project_name}-blue-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name
  iam_instance_profile { name = var.instance_profile_name }
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.app_sg_id]
  }
  user_data = base64encode(local.user_data)
}
resource "aws_launch_template" "green" {
  name_prefix   = "${var.project_name}-green-"
  image_id      = var.ami_id
  instance_type = var.instance_type
  key_name      = var.key_name
  iam_instance_profile { name = var.instance_profile_name }
  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.app_sg_id]
  }
  user_data = base64encode(local.user_data)
}
resource "aws_autoscaling_group" "blue" {
  name                = "${var.project_name}-blue-asg"
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity_blue
  vpc_zone_identifier = var.private_subnets
  target_group_arns   = [var.blue_target_group_arn]
  health_check_type   = "ELB"
  launch_template {
     id = aws_launch_template.blue.id
      version = "$Latest"
      }
  tag { 
    key = "Name"
     value = "${var.project_name}-blue" 
     propagate_at_launch = true
      }

  tag {
     key = "Color" 
     value = "blue" 
     propagate_at_launch = true 
     }
}
resource "aws_autoscaling_group" "green" {
  name                = "${var.project_name}-green-asg"
  min_size            = var.min_size
  max_size            = var.max_size
  desired_capacity    = var.desired_capacity_green
  vpc_zone_identifier = var.private_subnets
  target_group_arns   = [var.green_target_group_arn]
  health_check_type   = "ELB"
  launch_template {
     id = aws_launch_template.green.id 
     version = "$Latest" 
     }
  tag {
     key = "Name" 
     value = "${var.project_name}-green"
      propagate_at_launch = true 
      }
  tag { 
    key = "Color"
     value = "green" 
     propagate_at_launch = true 
     }
}
