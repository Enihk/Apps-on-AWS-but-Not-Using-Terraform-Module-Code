resource "tls_private_key" "dashboard_keypair" {
  algorithm = "ED25519"
}

locals {
  private_key_filename = "${var.prefix}-ssh-key.pem"
}

resource "aws_key_pair" "dashboard_keypair" {
  key_name   = local.private_key_filename
  public_key = tls_private_key.dashboard_keypair.public_key_openssh
}

resource "local_file" "private_key" {
  content         = tls_private_key.dashboard_keypair.private_key_openssh
  filename        = local.private_key_filename
  file_permission = "0400"
}