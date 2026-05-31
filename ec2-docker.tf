provider "aws" {
  region = "eu-west-2"
}

resource "aws_instance" "webserver" {
  ami           = "ami-0c55b159cbfafe1f0" # Ubuntu 22.04 LTS in eu-west-2
  instance_type = "t3.small"
  key_name      = "london-ec2"

  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y docker.io docker-compose
    systemctl enable docker
    systemctl start docker
    # Clone your repo and run docker-compose
    git clone https://github.com/ruwendraben/website-pos.git /app
    cd /app
    docker-compose up -d
  EOF

  tags = {
    Name = "webserver-demo"
  }
}

resource "aws_security_group" "web_sg" {
  name        = "webserver-sg"
  description = "Allow HTTP, HTTPS, and SSH"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "public_ip" {
  value = aws_instance.webserver.public_ip
}
