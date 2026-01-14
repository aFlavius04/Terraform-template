provider "aws" {
  region = "eu-central-1"
}

# 1. Utilizare modul de networking
module "network" {
  source = "../../modules/networking"

  env                  = "dev"
  vpc_cidr             = "10.0.0.0/16"
  public_subnets_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
  azs                  = ["eu-central-1a", "eu-central-1b"]
}

# 2. BASTION
module "bastion" {
  source = "../../modules/compute"

  env           = "dev"
  app_name      = "bastion"
  instance_type = "t3.micro"
  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.public_subnet_ids[0]

  # Regula ssh pentru bastion
  ingress_rules = [
    { port = 22, cidrs = ["89.x.x.x/32"] } # IP personal
  ]

  # Bastionul nu are nevoie de user_data complex, doar cheie ssh
  user_data_script = ""
}

# 3. Utilizare modul Compute pentru Nginx
module "nginx_server" {
  source = "../../modules/compute"

  env           = "dev"
  app_name      = "nginx"
  instance_type = "t3.micro"

  # Injectare de dependinte: Iau VPC-ul si Subnet-ul din modulul de retea
  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.public_subnet_ids[0]

  allow_ssh_from_sg_id = module.bastion.security_group_id

  # Reguli de firewall specifice Nginx
  ingress_rules = [
    { port = 80, cidrs = ["0.0.0.0/0"] }
  ]

  # Configurare automata (fara remote-exec)
  user_data_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y nginx
    echo "<h1>Deployed via Modular Terraform</h1>" > /var/www/html/index.html
    systemctl enable nginx
    systemctl start nginx
  EOF
}

# 4. Utilizam modulul de Compute pentru Grafana
module "grafana_server" {
  source = "../../modules/compute"

  env           = "dev"
  app_name      = "grafana"
  instance_type = "t3.micro"

  vpc_id        = module.network.vpc_id
  subnet_id     = module.network.public_subnet_ids[1] # in al doilea subnet
  allow_ssh_from_sg_id = module.bastion.security_group_id

  ingress_rules = [
    { port = 3000, cidrs = ["0.0.0.0/0"] }
  ]

  user_data_script = <<-EOF
    #!/bin/bash
    sudo apt-get install -y apt-transport-https software-properties-common wget
    sudo mkdir -p /etc/apt/keyrings/
    wget -q -O - https://apt.grafana.com/gpg.key | gpg --dearmor | sudo tee /etc/apt/keyrings/grafana.gpg > /dev/null
    echo "deb [signed-by=/etc/apt/keyrings/grafana.gpg] https://apt.grafana.com stable main" | sudo tee /etc/apt/sources.list.d/grafana.list
    sudo apt-get update
    sudo apt-get install -y grafana
    sudo systemctl daemon-reload
    sudo systemctl start grafana-server
    sudo systemctl enable grafana-server
  EOF
}