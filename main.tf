

provider "aws" {
  
  region  = var.region
  profile = var.devops_profile
}

module "network" {
  source             = "./modules/network"
  name               = var.project
  vpc_cidr           = "10.0.0.0/16"
  public_subnet_cidr = "10.0.1.0/24"
  az                 = var.az
 
}

module "security_group" {
  source = "./modules/security-group"
  name   = var.project
  vpc_id = module.network.vpc_id
  
}

resource "aws_instance" "ec2" {
  count                  = 2  # <-- This line creates 2 instances
  ami                    = var.ami_id
  instance_type          = var.instance_type
  subnet_id              = module.network.public_subnet_id
  vpc_security_group_ids = [module.security_group.sg_id]
  key_name               = var.key_name

  root_block_device {
    volume_size           = 20
    volume_type           = "gp3"
    delete_on_termination = true
  }

  tags = {
    Name = "${var.project}-ec2-${count.index + 1}"  # gives each instance a unique name
  }
}
