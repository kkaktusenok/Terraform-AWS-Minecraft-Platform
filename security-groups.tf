# IPv4 of the machine running Terraform, used when ssh_allowed_cidr is not set
data "http" "myip" {
  url = "https://checkip.amazonaws.com"
}

locals {
  ssh_cidr = coalesce(var.ssh_allowed_cidr, "${chomp(data.http.myip.response_body)}/32")
}

resource "aws_security_group" "minecraft" {
  name        = "${local.name}-all"
  description = "SSH + Minecraft + egress"
  vpc_id      = aws_vpc.main_vpc.id

  ingress {
    description = "SSH from one address only"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [local.ssh_cidr]
  }

  ingress {
    description = "Minecraft from internet"
    from_port   = 25565
    to_port     = 25565
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${local.name}-sg" }
}
