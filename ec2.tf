resource "aws_key_pair" "my_key" {
    key_name = "${var.env}-terraform-key-ec2"
    public_key = file("terraform-key-ec2.pub")
    tags = {
        Environment = var.env 
    }
}

# VPC & security group

resource aws_default_vpc default {

}

resource "aws_security_group" "my_security_group" {
    name = "${var.env}-automate-sg"
    description = "Allow SSH and HTTP inbound traffic"
    vpc_id = aws_default_vpc.default.id 

    #inbound rule

    ingress {
        from_port   = 22
        to_port     = 22
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "ssh open"
    }
    ingress {
        from_port   = 80
        to_port     = 80
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "http open"
    }
    ingress {
        from_port   = 8000
        to_port     = 8000
        protocol    = "tcp"
        cidr_blocks = ["0.0.0.0/0"]
        description = "app"
    }
    # outbound rule
    egress {
        from_port = 0
        to_port = 0
        protocol = "-1"
        cidr_blocks = ["0.0.0.0/0"]
        description = "allow all outbound traffic"
    }


    tags = {
        Name = "${var.env}-automate-sg"
        Environment = var.env
    }

}

#ec2 instance

resource "aws_instance" "my_ec2_instance" {
    for_each = tomap({
        terraform-ec2-instance = "t3.small"
        terraform-ec2-instance-2 = "t3.micro"
        # terraform-ec2-instance-3 = "t8i.small"
    })

    depends_on = [aws_security_group.my_security_group, aws_key_pair.my_key]

    key_name = aws_key_pair.my_key.key_name
    security_groups = [ aws_security_group.my_security_group.name]
    instance_type = each.value
    ami = var.ec2_ami_id #ubuntu 22.04 LTS
    user_data = file("install_nginx.sh")

    root_block_device {
        volume_size = var.env == "prd" ? 20 : var.ec2_default_root_storage_size
        volume_type = "gp3"
    }
    tags = {
        Name = each.key
        Environment = var.env
    }
}

# resource "aws_instance" "my_new_instance" {
#     ami = "unknown"
#     instance_type = "unknown"
# }