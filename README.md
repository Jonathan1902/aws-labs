# 🌐 AWS Cloud Labs by Jon Costa: Arquiteturas e Engenharia de Dados

Este repositório é um laboratório prático contínuo (hands-on) focado em aprofundar conhecimentos e habilidades de Engenharia de Dados e Arquitetura de Soluções na Amazon Web Services (AWS).
O objetivo é transformar conceitos teóricos em implementações robustas e funcionais, alinhadas às boas práticas do AWS Well-Architected Framework.

## 🎯 Meta e Foco de Carreira

Este projeto é uma jornada estruturada para consolidar a proficiência em design de sistemas de grande escala, visando a obtenção da certificação AWS Certified Solutions Architect – Professional (SAP-C02) e apoiar a comunidade no estudo dos conceitos de AWS.

🛠️ Tecnologias e Ferramentas Utilizadas

|Categoria |Principais Serviços/Linguagens |
|----------|---------------------------------|
Infraestrutura como Código (IaC) |Terraform
Linguagens de Programação |Python
Rede & Segurança | VPC, NACL, Security Groups

## 🗺️ Índice e Progresso dos Laboratórios

Os labs estão organizados por conceitos fundamentais dentro da Nuvem. O status é atualizado conforme a conclusão do README.md e do código IaC.

| Categoria | Lab (Link) | Foco Principal | Status |
|-----------|------------|----------------|--------|
| Redes |  | Conceitos de Rede | 🚧 Em Progresso|
| Redes |  | VPC Peering | 🚧 Em Progresso|
| Redes |  | Transit Gateway | 🚧 Em Progresso|


## 💡 Como Usar Este Repositório (🚧 Em Construção)

<!-- Para replicar os laboratórios, siga a estrutura dentro de cada pasta de Lab_XX:
Requisitos: Verifique os pré-requisitos listados no README.md do lab.
Infraestrutura: Navegue até a pasta iac/ e utilize o código Terraform para provisionar os recursos necessários.
Código: Adicione os scripts Python ou PySpark da pasta src/ aos serviços (Lambda, Glue, etc.).
Teste: Siga os passos de teste e verificação (screenshots na pasta docs/).
-->

### Requisitos

1. Docker instalado e configurado
2. Familiaridade com conceitos de IaC usando o Terraform
3. Conhecimento de linha de comando (Shell)
4. Clonar repositório para sua máquina local
5. Criar o Container base para uso

#### Criação do Container

O objetivo de criar o container é ter uma ambiente padronizado e configurado para criarmos a nossa infraestrutura.
Não é obrigatório o uso dele para a criação dos recursos, mas para fortelecer a fluência em ambientes Linux e ferramentas de linha de comando.

1. Abra o Terminal e entre no diretório principal do repositório, onde temos o arquivo Dockerfile

2. Execute o comando de criação do container

    ```
    docker build -t aws-labs:labs .
    ```

3. Execute o comando de criação do container

    ```
    docker run -dit --name aws-labs-sap -v ./aws-labs:/aws-labs aws-labs:labs /bin/bash
    ```

4. Validar que o container subiu e está de pé

    ```
    docker ps -f name=aws-labs-sap
    ```

4. Conecte-se no container que criou

    ```
    docker exec -it aws-labs-sap /bin/bash
    ```

5. Verifique as versões do Terraform e do AWS CLI

    ```
    terraform version
    aws --version
    ```

## Contato

Estou aberto a feedback, sugestões de melhoria e discussões sobre novos desafios.

🔗 Conecte-se comigo no LinkedIn: [Jonathan Costa](https://www.linkedin.com/in/jonathan-sc/)