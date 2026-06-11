### Counting Service EC2

resource "aws_instance" "counting" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.counting_type
  key_name                    = aws_key_pair.dashboard_keypair.key_name
  subnet_id                   = aws_subnet.counting.id
  vpc_security_group_ids      = [aws_security_group.counting_sg.id]
  user_data                   = file("${path.module}/scripts/count.sh")
  user_data_replace_on_change = true

  tags = {
    Name = "${var.prefix}-counting_ec2"
  }
}


### Dashboard Service EC2

resource "aws_instance" "dashboard" {
  ami                         = data.aws_ami.ubuntu.id
  instance_type               = var.dashboard_type
  associate_public_ip_address = true
  key_name                    = aws_key_pair.dashboard_keypair.key_name
  subnet_id                   = aws_subnet.dashboard.id
  vpc_security_group_ids      = [aws_security_group.dashboard_sg.id]


  user_data = templatefile("${path.module}/scripts/dash.sh", {
    counting_private_ip = aws_instance.counting.private_ip
    private_key         = tls_private_key.dashboard_keypair.private_key_openssh
  })
  user_data_replace_on_change = true

  tags = {
    Name = "${var.prefix}-dahboard_ec2"
  }
}
