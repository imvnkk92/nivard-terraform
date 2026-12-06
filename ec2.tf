# ec2.tf - Serveur backend NIVARD sur AWS

# Clé SSH pour se connecter au serveur
resource "aws_key_pair" "nivard" {
  key_name   = "nivard-key"
  public_key = file("~/.ssh/nivard.pub")
}

# Instance EC2 - le serveur backend
resource "aws_instance" "backend" {
  ami                    = "ami-018ced63cf0e10415"
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]
  key_name               = aws_key_pair.nivard.key_name

  user_data = <<-EOF
    #!/bin/bash
    yum update -y
    yum install -y docker
    systemctl start docker
    systemctl enable docker
    usermod -aG docker ec2-user
  EOF

  tags = {
    Name    = "nivard-backend"
    Project = "nivard-btp"
  }
}

# IP publique fixe pour le serveur
resource "aws_eip" "backend" {
  instance = aws_instance.backend.id
  domain   = "vpc"

  tags = {
    Name = "nivard-backend-eip"
  }
}

# Afficher l'IP publique après création
output "backend_ip" {
  value       = aws_eip.backend.public_ip
  description = "IP publique du serveur backend"
}

resource "aws_ecr_repository" "nivard_backend" {
  name = "nivard-backend"
}

# SNS Topic pour les alertes email
resource "aws_sns_topic" "alertes" {
  name = "nivard-alertes"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alertes.arn
  protocol  = "email"
  endpoint  = "kevin.jean92110@gmail.com"
}

# Alarme CloudWatch - CPU élevé
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "CPU-EC2-Nivard"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 120
  statistic           = "Average"
  threshold           = 80
  alarm_description   = "CPU EC2 Nivard depasse 80%"
  alarm_actions       = [aws_sns_topic.alertes.arn]

  dimensions = {
    InstanceId = aws_instance.backend.id
  }
}