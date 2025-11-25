# Usa uma imagem Red Hat-like recente e leve como base
FROM fedora:latest

# Define variáveis de ambiente para a instalação
ENV TERRAFORM_VERSION="1.14.0"
ENV WORK_DIR="/aws-labs"

# --- 1. INSTALAÇÃO DE DEPENDÊNCIAS BÁSICAS ---
# Instala utilitários essenciais e o unzip (necessário para o Terraform e AWS CLI v2)
RUN dnf update -y && \
    dnf install -y \
    openssh-clients \
    curl \
    unzip \
    vim \
    python3 && \
    dnf clean all

# --- 2. INSTALAÇÃO DO AWS CLI V2 ---
# Baixa o pacote de instalação do AWS CLI V2, descompacta e executa o instalador.
RUN curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "awscliv2.zip" && \
    unzip awscliv2.zip && \
    ./aws/install && \
    rm -rf awscliv2.zip aws

# --- 3. INSTALAÇÃO DO TERRAFORM ---
# Baixa a versão específica do Terraform, descompacta para /usr/local/bin e limpa.
RUN curl -LO "https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip" && \
    unzip "terraform_${TERRAFORM_VERSION}_linux_amd64.zip" && \
    mv terraform /usr/local/bin/ && \
    rm -f "terraform_${TERRAFORM_VERSION}_linux_amd64.zip"

# --- 4. PASTA DE TRABALHO ---
# Cria a pasta de trabalho e define como diretório de entrada
RUN mkdir -p ${WORK_DIR}

WORKDIR ${WORK_DIR}

# --- 5. MAPEAMENTO DE VOLUME ---
# Cria o ponto de montagem para mapear o volume
VOLUME ${WORK_DIR}

# Comando padrão para manter o container ativo se necessário, ou apenas shell
CMD ["/bin/bash"]