# Get existing default VPC
data "aws_vpc" "default" {
  default = true
}

# Get existing subnet in AZ
data "aws_subnet" "default" {
  availability_zone = "ap-south-1a"
}

# Key Pair
resource "aws_key_pair" "mykey" {
  key_name   = "demo-key"
  public_key = file("id_ed25519.pub")
}

# Security Group
resource "aws_security_group" "my_sg" {

  name        = "demo-sg"
  description = "Allow SSH HTTP HTTPS"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "demo-sg"
  }
}

# Ubuntu AMI
data "aws_ami" "ubuntu" {

  most_recent = true

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-*-amd64-server-*"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["099720109477"]
}

# EC2 Instance
resource "aws_instance" "my_ec2" {

  ami           = data.aws_ami.ubuntu.id
  instance_type = "t3.micro"

  subnet_id = data.aws_subnet.default.id

  key_name = aws_key_pair.mykey.key_name

  vpc_security_group_ids = [
    aws_security_group.my_sg.id
  ]

  associate_public_ip_address = true

  user_data = file("userdata.sh")

  tags = {
    Name = "Demo-EC2"
  }
}

# Outputs
output "ec2_public_ip" {
  description = "Public IP of EC2 instance"
  value       = aws_instance.my_ec2.public_ip
}

output "ec2_private_ip" {
  description = "Private IP of EC2 instance"
  value       = aws_instance.my_ec2.private_ip
}