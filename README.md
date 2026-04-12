# Foodly API

> API REST para redução de desperdício alimentar — implantada na Microsoft Azure

---

## Integrantes

| Nome | RM |
|---|---|
| Henrique Marques Sladkevicius | 560698 |
| Lucas Aurelio de Brito Chicote | 559366 |
| Lucas Gomes de Araujo Lopes | 559607 |

---

## Descrição da Solução

O **Foodly** é uma API REST desenvolvida em Java com Spring Boot que visa promover práticas sustentáveis relacionadas à alimentação, contribuindo para a redução de desperdício de alimentos e minimizando a emissão de gases nocivos ao meio ambiente.

O sistema identifica e disponibiliza alimentos próximos da data de vencimento, bem como produtos não entregues ou cancelados, tornando-os acessíveis para consumo consciente. Os itens são organizados em categorias como Salgados, Doces, Lanches, Bebidas e outros, podendo ser comercializados em kits sortidos a preços reduzidos.

---

## Benefícios ao Negócio

- **Redução de desperdício**: ao conectar restaurantes e consumidores com produtos próximos ao vencimento, o Foodly diminui o descarte desnecessário de alimentos
- **Sustentabilidade**: menor desperdício significa menor emissão de gases do efeito estufa gerados pela decomposição de alimentos
- **Economia para o consumidor**: produtos disponibilizados a preços reduzidos tornam o acesso à alimentação mais democrático
- **Receita adicional para restaurantes**: estabelecimentos monetizam produtos que seriam descartados
- **Escalabilidade em nuvem**: com a implantação na Microsoft Azure, a solução suporta crescimento de demanda sem necessidade de infraestrutura própria
- **Alta disponibilidade**: o Azure App Service garante disponibilidade 24/7 com monitoramento automático
- **Segurança dos dados**: banco de dados PostgreSQL gerenciado pelo Azure com SSL obrigatório e backups automáticos

---

## Arquitetura da Solução

> **Como adicionar a imagem da arquitetura:**
> 1. Salve o print da sua arquitetura como `arquitetura.png`
> 2. Coloque o arquivo na raiz do repositório (mesma pasta do README.md)
> 3. A imagem aparecerá automaticamente abaixo

<img src="arquitetura.png" width="100%" alt="Diagrama de Arquitetura Macro - Foodly BackEnd" />

**Componentes:**
- **Usuário/Swagger UI** — acessa a API via HTTPS :443
- **Azure Container Registry (acrfoodly)** — armazena a imagem Docker `foodly-api:latest`
- **Azure App Service (foodly-api)** — executa a API em container Docker, porta 8080
- **Azure Database for PostgreSQL (foodly-postgres)** — banco de dados em nuvem, porta 5432

---

## Vídeo de Demonstração

> **Como adicionar o link do vídeo:**
> Substitua o link abaixo pelo link do seu vídeo no YouTube ou Google Drive

[![Vídeo de Demonstração](https://img.youtube.com/vi/Pw7cYdz6M4U/hqdefault.jpg)](https://youtu.be/Pw7cYdz6M4U?si=o66Hw6IWJjr8cy-p)

---

## Tecnologias Utilizadas

- Java 17
- Spring Boot 3.4.4
- Spring Security + JWT
- PostgreSQL (Azure Database for PostgreSQL)
- Flyway (migrations)
- Docker
- Azure App Service
- Azure Container Registry

---

## API em Produção

```
https://foodly-api.azurewebsites.net
```

**Swagger UI:**
```
https://foodly-api.azurewebsites.net/swagger-ui/index.html
```

---

## Como fazer o Deploy

### Pré-requisitos

- Docker Desktop instalado
- Azure CLI instalado (`az`)
- Java 17 instalado
- Gradle instalado

### Passo 1 — Clonar o repositório

```bash
git clone https://github.com/SEU_USUARIO/SEU_REPOSITORIO.git
cd SEU_REPOSITORIO
```

### Passo 2 — Login no Azure

```bash
az login
```

### Passo 3 — Criar os recursos no Azure

```bash
# Resource Group
az group create --name rg-foodly --location brazilsouth

# PostgreSQL
az postgres flexible-server create \
  --resource-group rg-foodly \
  --name foodly-postgres \
  --location brazilsouth \
  --admin-user foodlyadmin \
  --admin-password Foodly@2024! \
  --sku-name Standard_B1ms \
  --tier Burstable \
  --storage-size 32 \
  --version 16 \
  --public-access none

# Banco de dados
az postgres flexible-server db create \
  --resource-group rg-foodly \
  --server-name foodly-postgres \
  --database-name foodly

# Liberar acesso dos serviços Azure ao banco
az postgres flexible-server firewall-rule create \
  --resource-group rg-foodly \
  --name foodly-postgres \
  --rule-name AllowAzureServices \
  --start-ip-address 0.0.0.0 \
  --end-ip-address 0.0.0.0

# Container Registry
az acr create \
  --resource-group rg-foodly \
  --name acrfoodly \
  --sku Basic \
  --admin-enabled true
```

### Passo 4 — Build e Push da imagem Docker

```bash
# Build do JAR
./gradlew bootJar

# Build da imagem
docker build -t foodly-api .

# Login no ACR (use as credenciais do comando abaixo)
az acr credential show --name acrfoodly

docker login acrfoodly.azurecr.io

# Tag e Push
docker tag foodly-api acrfoodly.azurecr.io/foodly-api:latest
docker push acrfoodly.azurecr.io/foodly-api:latest
```

### Passo 5 — Criar o App Service

```bash
# Plano
az appservice plan create \
  --name plan-foodly \
  --resource-group rg-foodly \
  --is-linux \
  --sku B1

# Web App
az webapp create \
  --resource-group rg-foodly \
  --plan plan-foodly \
  --name foodly-api \
  --deployment-container-image-name acrfoodly.azurecr.io/foodly-api:latest

# Configurar credenciais do ACR
az webapp config container set \
  --resource-group rg-foodly \
  --name foodly-api \
  --container-registry-url https://acrfoodly.azurecr.io \
  --container-registry-user acrfoodly \
  --container-registry-password SUA_SENHA_ACR

# Variáveis de ambiente
az webapp config appsettings set \
  --resource-group rg-foodly \
  --name foodly-api \
  --settings \
    DB_URL="jdbc:postgresql://foodly-postgres.postgres.database.azure.com:5432/foodly?sslmode=require" \
    DB_USER="foodlyadmin" \
    DB_PASSWORD="Foodly@2024!" \
    JWT_SECRET="foodly-jwt-secret-producao-2024" \
    WEBSITES_PORT=8080
```

### Passo 6 — Verificar o deploy

```bash
az webapp log tail --resource-group rg-foodly --name foodly-api
```

Aguarde aparecer:
```
Started FoodlyApplication in X seconds
```

---

## Como Testar o CRUD

Acesse o Swagger UI:
```
https://foodly-api.azurewebsites.net/swagger-ui/index.html
```

### 1. Registrar usuário Admin

**POST /auth/register**
```json
{
  "nome": "Admin Foodly",
  "email": "admin@foodly.com",
  "senha": "123456",
  "cep": "01310-100",
  "role": "ROLE_ADMIN"
}
```

### 2. Fazer Login e copiar o token

**POST /auth/login**
```json
{
  "email": "admin@foodly.com",
  "senha": "123456"
}
```

Resposta esperada:
```json
{
  "token": "eyJhbGciOiJIUzI1NiJ9...",
  "nome": "Admin Foodly",
  "email": "admin@foodly.com",
  "role": "ROLE_ADMIN"
}
```

> Copie o token e clique em **Authorize** no Swagger. Digite `Bearer SEU_TOKEN` e clique em Authorize.

---

### CRUD de Categorias (Tabela 1)

#### + Inclusão — POST /categorias
```json
{
  "nome": "Salgados"
}
```

Resposta esperada:
```json
{
  "id": 9,
  "nome": "Salgados"
}
```

#### Consulta — GET /categorias

Sem body. Retorna todas as categorias:
```json
[
  { "id": 1, "nome": "Lanches" },
  { "id": 2, "nome": "Bebidas" },
  { "id": 9, "nome": "Salgados" }
]
```

#### X Exclusão — DELETE /categorias/{id}

Informe o `id` retornado no POST (ex: 9). Retorna status 200 OK.

---

### CRUD de Produtos (Tabela 2 — relacionada com Categorias)

#### + Inclusão — POST /produtos
```json
{
  "nome": "Coxinha de Frango",
  "descricao": "Coxinha crocante recheada de frango desfiado",
  "preco": 7.50,
  "categoriaId": 1,
  "restauranteId": 1
}
```

Resposta esperada:
```json
{
  "id": 1,
  "nome": "Coxinha de Frango",
  "descricao": "Coxinha crocante recheada de frango desfiado",
  "preco": 7.50,
  "categoria": "Lanches",
  "restaurante": "Restaurante Exemplo"
}
```

#### Consulta — GET /produtos

Sem body. Retorna todos os produtos com suas categorias.

#### Consulta por categoria — GET /produtos/categoria/{id}

Informe `id = 1` para ver produtos da categoria Lanches. Demonstra o relacionamento entre as tabelas.

#### X Exclusão — DELETE /produtos/{id}

Informe o `id` retornado no POST. Retorna status 200 OK.

---

### Bônus — Consulta de CEP

#### GET /usuarios/cep/{cep}

Informe `cep = 01310100`. Retorna:
```json
{
  "cep": "01310-100",
  "logradouro": "Avenida Paulista",
  "bairro": "Bela Vista"
}
```

---

## DDL das Tabelas

```sql
CREATE TABLE usuarios (
    id     BIGSERIAL PRIMARY KEY,
    nome   VARCHAR(100)  NOT NULL,
    email  VARCHAR(100)  NOT NULL UNIQUE,
    senha  VARCHAR(255)  NOT NULL,
    role   VARCHAR(30)   NOT NULL,
    cep    VARCHAR(9),
    rua    VARCHAR(150),
    bairro VARCHAR(100)
);

CREATE TABLE categorias (
    id   BIGSERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE restaurantes (
    id         BIGSERIAL PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    descricao  VARCHAR(255),
    categoria  VARCHAR(100),
    imagem_url VARCHAR(500),
    dono_id    BIGINT NOT NULL,
    CONSTRAINT fk_restaurante_dono FOREIGN KEY (dono_id) REFERENCES usuarios(id)
);

CREATE TABLE produtos (
    id             BIGSERIAL PRIMARY KEY,
    nome           VARCHAR(100)   NOT NULL,
    descricao      VARCHAR(255),
    preco          NUMERIC(10, 2) NOT NULL,
    imagem_url     VARCHAR(500),
    categoria_id   BIGINT NOT NULL,
    restaurante_id BIGINT NOT NULL,
    CONSTRAINT fk_produto_categoria   FOREIGN KEY (categoria_id)   REFERENCES categorias(id),
    CONSTRAINT fk_produto_restaurante FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
);

CREATE TABLE pedidos (
    id             BIGSERIAL PRIMARY KEY,
    cliente_id     BIGINT         NOT NULL,
    restaurante_id BIGINT         NOT NULL,
    total          NUMERIC(10, 2) NOT NULL,
    status         VARCHAR(30)    NOT NULL,
    criado_em      TIMESTAMP      NOT NULL,
    CONSTRAINT fk_pedido_cliente     FOREIGN KEY (cliente_id)     REFERENCES usuarios(id),
    CONSTRAINT fk_pedido_restaurante FOREIGN KEY (restaurante_id) REFERENCES restaurantes(id)
);

CREATE TABLE itens_pedido (
    id             BIGSERIAL PRIMARY KEY,
    pedido_id      BIGINT         NOT NULL,
    produto_id     BIGINT         NOT NULL,
    quantidade     INTEGER        NOT NULL,
    preco_unitario NUMERIC(10, 2) NOT NULL,
    CONSTRAINT fk_item_pedido  FOREIGN KEY (pedido_id)  REFERENCES pedidos(id),
    CONSTRAINT fk_item_produto FOREIGN KEY (produto_id) REFERENCES produtos(id)
);
```
