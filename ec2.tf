resource "aws_key_pair" "my_key" {
  key_name   = "terra-key-ec2-ansible"
  public_key = file("terra-key-ansible-ec2.pub")
}

resource "aws_default_vpc" "default" {}

resource "aws_security_group" "my_security_group" {
  name        = "automate-sg"
  description = "Security Group for Terraform + Ansible"
  vpc_id      = aws_default_vpc.default.id

  # SSH
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "SSH"
  }

  # HTTP
  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "HTTP"
  }

  # Flask / Demo App
  ingress {
    from_port   = 8000
    to_port     = 8000
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
    description = "Flask"
  }

  # Allow all outbound traffic
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "automate-sg"
  }
}

resource "aws_instance" "my_instance" {

  for_each = tomap({
    TWS-Junoon-Master = "ami-06468be052a4195a6" # Ubuntu
    TWS-Junoon-1      = "ami-06468be052a4195a6" # Ubuntu
    TWS-Junoon-2      = "ami-02549ba88824a9726" # Redhat
    TWS-Junoon-3      = "ami-0d0463f1527996442" # Amazon Linux
  })

  depends_on = [
    aws_key_pair.my_key,
    aws_security_group.my_security_group
  ]

  ami           = each.value
  instance_type = "t3.micro"

  key_name = aws_key_pair.my_key.key_name

  vpc_security_group_ids = [
    aws_security_group.my_security_group.id
  ]

  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name = each.key
  }
}