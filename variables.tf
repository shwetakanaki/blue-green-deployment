variable "aws_region" {
   type = string 
   default = "ap-south-1" 
   }
variable "project_name" {
   type = string 
   default = "jenkins-bg-app"
    }
variable "vpc_cidr" {
   type = string 
   default = "10.0.0.0/16" 
   }
variable "public_subnet_cidrs" {
  type = list(string)
  default = ["10.0.1.0/24","10.0.2.0/24"]
}
variable "private_subnet_cidrs" {
  type = list(string)
  default = ["10.0.11.0/24","10.0.12.0/24"]
}
variable "azs" {
  type = list(string)
  default = ["ap-south-1a","ap-south-1b"]
}
variable "app_ami_id" { type = string }
variable "jenkins_ami_id" { 
  type = string 
  default = "" 
  }
variable "instance_type" { 
  type = string 
  default = "t3.micro" 
  }
variable "artifact_bucket_name" { type = string }
variable "key_name" { 
  type = string 
default = null 
}
variable "desired_capacity_blue" { 
  type = number 
  default = 2 
  }
variable "desired_capacity_green" { 
  type = number
   default = 2 
   }
variable "max_size" {
   type = number 
   default = 4 
   }
variable "min_size" { 
  type = number 
  default = 2 
  }
variable "create_jenkins_server" {
  type = bool 
  default = false 
  }
variable "jenkins_instance_type" { 
  type = string 
  default = "t3.medium" 
  }
variable "jenkins_ingress_cidr" { 
  type = string 
  default = "0.0.0.0/0" 
  }
