resource "aws_instance" "minecraft" {
  ami                         = var.ami_id
  instance_type               = var.instance_type
  key_name                    = aws_key_pair.minecraft.key_name
  subnet_id                   = aws_subnet.public[0].id
  associate_public_ip_address = true
  vpc_security_group_ids      = [aws_security_group.minecraft.id]

  tags = merge(local.tags, {
    Name = "${local.name}-server"
  })

  # A new AMI means a new instance: start it before removing the old one
  lifecycle {
    create_before_destroy = true
  }
}
