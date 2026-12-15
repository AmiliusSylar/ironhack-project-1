# Outputs: whatever you need to reach and use your servers (the public address, the private addresses, the two URLs...).


# Public IP of the Web server 
output "web_public_ip" {
  description = "Public IP address of the Web server"
  value       = aws_instance.web.public_ip
}

# Private IP of the Worker server
output "worker_private_ip" {
  description = "Private IP address of the Worker server"
  value       = aws_instance.worker.private_ip
}

# Private IP of the Data server
output "data_private_ip" {
  description = "Private IP address of the Data server"
  value       = aws_instance.data.private_ip
}

# URL for the Vote application
output "vote_url" {
  description = "URL of the Vote application"
  value       = "http://${aws_instance.web.public_ip}"
}

# URL for the Result application
output "result_url" {
  description = "URL of the Result application"
  value       = "http://${aws_instance.web.public_ip}:8080"
}

