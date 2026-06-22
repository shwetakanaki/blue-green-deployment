locals {
  user_data = <<-EOF
#!/bin/bash
yum update -y
amazon-linux-extras install java-openjdk11 -y || true
yum install -y java-17-amazon-corretto git unzip wget docker
systemctl enable docker
systemctl start docker
wget -O /etc/yum.repos.d/jenkins.repo https://pkg.jenkins.io/redhat-stable/jenkins.repo
rpm --import https://pkg.jenkins.io/redhat-stable/jenkins.io-2023.key
yum install -y jenkins
usermod -aG docker jenkins
systemctl enable jenkins
systemctl start jenkins
EOF
}
resource "aws_instance" "this" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_id
  vpc_security_group_ids = [var.jenkins_sg_id]
  iam_instance_profile   = var.instance_profile_name
  key_name               = var.key_name
  associate_public_ip_address = true
  user_data = local.user_data
  tags = { Name = "${var.project_name}-jenkins" }
}
output "public_ip" { value = aws_instance.this.public_ip }
