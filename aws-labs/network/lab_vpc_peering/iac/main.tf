# ==========================================
# 1. Automação da Chave SSH (Key Pair)
# ==========================================

# Gera uma chave RSA de 4096 bits na memória do Terraform
resource "tls_private_key" "lab_key" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

# Cria a Key Pair na AWS usando a chave pública gerada acima
resource "aws_key_pair" "generated_key" {
  key_name   = "lab-peering-key"
  public_key = tls_private_key.lab_key.public_key_openssh
}

# Salva a chave privada em um arquivo local 'lab_key.pem'
resource "local_file" "private_key_pem" {
  content         = tls_private_key.lab_key.private_key_pem
  filename        = "${path.module}/lab_key.pem"
  file_permission = "0400" # Define permissão de leitura restrita (Linux/Mac)
}

# ==========================================
# 2. VPC A (Lado Público/Origem)
# ==========================================

resource "aws_vpc" "vpc_main" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "Lab-VPC-A" }
}

resource "aws_internet_gateway" "igw" {
  vpc_id = aws_vpc.vpc_main.id
  tags = { Name = "Lab-IGW-VPC-A" }
}

resource "aws_subnet" "subnet_public" {
  vpc_id                  = aws_vpc.vpc_main.id
  cidr_block              = "10.0.1.0/24"
  availability_zone       = "us-east-1a"
  map_public_ip_on_launch = true
  tags = { Name = "Lab-Subnet-Publica-A" }
}

resource "aws_route_table" "rt_public" {
  vpc_id = aws_vpc.vpc_main.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.igw.id
  }
  tags = { Name = "Lab-RT-Publica" }
}

resource "aws_route_table_association" "attach_rt_public" {
  subnet_id      = aws_subnet.subnet_public.id
  route_table_id = aws_route_table.rt_public.id
}

resource "aws_security_group" "sg_public" {
  name        = "allow_ssh_public"
  description = "Permite SSH de qualquer lugar"
  vpc_id      = aws_vpc.vpc_main.id

  ingress {
    description = "SSH from Internet"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  ingress {
    description = "ICMP from Internet"
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 3. VPC B (Lado Privado/Destino)
# ==========================================

resource "aws_vpc" "vpc_peer" {
  cidr_block           = "192.168.0.0/16"
  enable_dns_hostnames = true
  enable_dns_support   = true
  tags = { Name = "Lab-VPC-B" }
}

resource "aws_subnet" "subnet_private" {
  vpc_id            = aws_vpc.vpc_peer.id
  cidr_block        = "192.168.10.0/24"
  availability_zone = "us-east-1a"
  tags = { Name = "Lab-Subnet-Privada-B" }
}

resource "aws_security_group" "sg_private" {
  name        = "sg_private_lab"
  description = "SG para configurar no lab de Peering"
  vpc_id      = aws_vpc.vpc_peer.id

  # Sem ingress rules propositalmente para o lab

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ==========================================
# 4. Instâncias EC2
# ==========================================

data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"]
}

resource "aws_instance" "vm_publica" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.subnet_public.id
  vpc_security_group_ids = [aws_security_group.sg_public.id]
  key_name               = aws_key_pair.generated_key.key_name # Referência à chave criada automaticamente

  tags = { Name = "VM-Publica-Origem" }
}

resource "aws_instance" "vm_privada" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.subnet_private.id
  vpc_security_group_ids = [aws_security_group.sg_private.id]
  key_name               = aws_key_pair.generated_key.key_name # Referência à chave criada automaticamente

  tags = { Name = "VM-Privada-Destino" }
}

# ==========================================
# 5. Outputs
# ==========================================

output "instrucoes_de_acesso" {
  value = <<EOT
  
  ✅ Lab Provisionado com Sucesso!

  1. A chave privada foi salva no arquivo: ./lab_key.pem
  2. Para acessar a VM Publica, use:
     ssh -i lab_key.pem ubuntu@${aws_instance.vm_publica.public_ip}

  3. IP Privado da VM de Destino (para teste de ping): ${aws_instance.vm_privada.private_ip}
  
EOT
  description = "Instruções finais para o estudante"
}