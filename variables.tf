variable "ec2_instance_type" {

  default = "t3.small"
  type = string

}

variable "ec2_default_root_storage_size" {

  default = 10 
  type = number

}

variable "ec2_ami_id" {
    default = "ami-0b31b62e84f68cacd" #ubuntu
    type = string
}

variable "env" {
    default = "dev"
    type = string
}