terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}


provider "aws" {
  region = "ap-south-1"
}


variable "cidr_block" {
 default = "10.0.0.0/16"
}

resource "aws_key_pair" "dockerKey" {
  key_name = "docker-key"
  public_key = file("/home/subin/Downloads/test-ec2.pub")
}

resource "aws_security_group" "webSg" {
  name = "aws_security"
  description = "security group for ec2"

  ingress {
    description = "ssh"
    protocol = "tcp"
    from_port = 22
    to_port = 22
    cidr_blocks = ["0.0.0.0/0"]
  }

   ingress {
    description = "HTTP"
    protocol = "tcp"
    from_port = 80
    to_port = 80
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol = "-1"
    from_port = 0
    to_port = 0
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_instance" "web" {
  ami = "ami-02d26659fd82cf299"
  instance_type = "t2.micro"
  key_name = aws_key_pair.dockerKey.key_name
  vpc_security_group_ids = [aws_security_group.webSg.id]

  connection {
    type = "ssh"
    user = "ubuntu"
    private_key = file("/home/subin/Downloads/test-ec2.pem")
    host = self.public_ip
  }


  root_block_device {
    volume_size = 30
    volume_type = "gp2"
  }

  provisioner "local-exec" {
    command = "touch dynamic_inventory.ini"
  }

  provisioner "remote-exec" {
    inline = [
      "echo 'EC2 instance is ready.'"
    ]
  }
}


data "template_file" "inventory" {
  template = <<-EOT
    [ec2_instances] 
    ${aws_instance.web.public_ip} ansible_user=ubuntu ansible_ssh_private_key_file=/home/subin/Downloads/test-ec2.pem
    EOT
}

resource "local_file" "dynamic_inventory" {
  depends_on = [aws_instance.web]

  filename = "${path.module}/dynamic_inventory.ini"
  content  = data.template_file.inventory.rendered

  provisioner "local-exec" {
    command = "chmod 400 ${local_file.dynamic_inventory.filename}"
  }
}

resource "null_resource" "run_ansible" {
  depends_on = [local_file.dynamic_inventory]

  provisioner "local-exec" {
    command = "ansible-playbook -i ../ansible/dynamic_inventory.ini ../ansible/docker-install.yml"
    working_dir = path.module
  }
}


output "public_ip" {
  value = aws_instance.web.public_ip
}