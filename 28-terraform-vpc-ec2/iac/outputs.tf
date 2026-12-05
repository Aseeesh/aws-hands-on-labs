output "url" {
  value = "http://${aws_instance.web.public_ip}/"
}

output "instance_id" {
  value = aws_instance.web.id
}

output "vpc_id" {
  value = aws_vpc.lab.id
}
