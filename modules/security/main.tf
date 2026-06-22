resource "aws_security_group" "alb" {
  name        = "${var.project_name}-alb-sg"
  description = "ALB SG"
  vpc_id      = var.vpc_id
  ingress { 
    from_port = 80 
    to_port = 80
     protocol = "tcp"
      cidr_blocks = [var.alb_ingress_cidr] 
      }
  egress  { 
    from_port = 0 
    to_port = 0 
    protocol = "-1" 
    cidr_blocks = ["0.0.0.0/0"] 
    }
}
resource "aws_security_group" "app" {
  name        = "${var.project_name}-app-sg"
  description = "App SG"
  vpc_id      = var.vpc_id
  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.alb.id]
  }
  ingress {
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    cidr_blocks     = [var.jenkins_ingress_cidr]
  }
  egress { 
    from_port = 0 
  to_port = 0 
  protocol = "-1" 
  cidr_blocks = ["0.0.0.0/0"] 
  }
}
resource "aws_security_group" "jenkins" {
  name   = "${var.project_name}-jenkins-sg"
  vpc_id = var.vpc_id
  ingress {
     from_port = 8080
   to_port = 8080
    protocol = "tcp"
     cidr_blocks = [var.jenkins_ingress_cidr] 
     }
  ingress {
     from_port = 22 
     to_port = 22 
     protocol = "tcp" 
     cidr_blocks = [var.jenkins_ingress_cidr] 
     }
  egress  {
     from_port = 0 
  to_port = 0 
  protocol = "-1" 
  cidr_blocks = ["0.0.0.0/0"] 
  }
}
