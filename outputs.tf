output "dashboard_public_ip" {
  value = aws_eip.dashboard_eip.public_ip
}
output "dashboard_priavte_ip" {
  value = aws_instance.dashboard.private_ip
}

output "counting_private_ip" {
  value = aws_instance.counting.private_ip
}

output "dashboard_private_key" {
  description = "Private key for SSH access"
  value       = tls_private_key.dashboard_keypair.private_key_openssh
  sensitive   = true
}
