variable "env" { type = string }
variable "app_name" { type = string }
variable "vpc_id" { type = string }
variable "subnet_id" { type = string }
variable "instance_type" { type = string }
variable "user_data_script" { type = string }
variable "ingress_rules" {
  type = list(object({
    port  = number
    cidrs = list(string)
  }))
}
variable "allow_ssh_from_sg_id" {
  type    = string
  default = null
  description = "ID-ul Security Group-ului de Bastion de la care acceptam SSH"
}
