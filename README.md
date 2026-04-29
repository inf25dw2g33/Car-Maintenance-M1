# Car Maintenance API - Sistema de Gestão de Manutenção Automóvel

Repositório criado no âmbito da disciplina **Desenvolvimento Web II** da Licenciatura em Informática da **Universidade da Maia (UMAIA)**.

**Grupo 33** - Momento de Avaliação 1 (2025/26)

**Desenvolvido por:**

- [@César Ramos](https://github.com/devCesarRamos)
- [@Gonçalo Cidras](https://github.com/devCidras)
- [@Jorge Espogeira](https://github.com/JorgeEspogeira)

---

## Descrição do Projeto

O **Car Maintenance API** é uma aplicação web para gestão de manutenção de automóveis, desenvolvida com uma arquitetura REST utilizando **Express.js** e **MySQL**.

O sistema permite gerir utilizadores, veículos, tipos de serviços, registos de manutenção e mecânicos através de uma API REST protegida por autenticação JWT (OAuth 2.0 style).

### Características Principais

- **API REST** desenvolvida com **Express.js** (Node.js)
- **Autenticação e Autorização** com JWT (OAuth 2.0 style Bearer Tokens)
- **Base de dados MySQL** com relações 1:N
- **Autorização por recurso** - utilizador só acede aos seus próprios veículos e registos
- **Log de utilizador autenticado** em cada pedido na consola
- **Documentação OpenAPI 3.0** disponível em `/api-docs`
- **Collection Postman** completa com 24 requests
- **Docker multi-container** (2 containers: MySQL + Node.js)
- **155+ registos** de teste pré-carregados

---

## Organização do Repositório

```
Car-Maintenance-M1-main/
│
├── src/
│   ├── api/                      # API Express.js
│   │   ├── src/
│   │   │   ├── config/           # Configuração da BD
│   │   │   ├── middleware/       # Middleware de autenticação JWT
│   │   │   ├── routes/           # Rotas REST (CRUD)
│   │   │   ├── swagger/          # Especificação OpenAPI 3.0
│   │   │   └── index.js          # Entrada da aplicação
│   │   ├── Dockerfile
│   │   └── package.json
│   │
│   ├── db/                       # Base de dados MySQL
│   │   ├── init.sql              # Schema e dados iniciais
│   │   └── Dockerfile
│   │
│   ├── postman/                  # Collection Postman
│   │   └── Car_Maintenance_API.postman_collection.json
│   │
│   └── docker-compose.yml        # Orquestração de containers
│
├── doc/                          # Documentação do projeto
│   ├── c1.md
│   ├── c2.md
│   ├── c3.md
│   └── c4.md
│
├── .gitignore
├── LICENSE
└── README.md
```

---

## Recursos da API

A API disponibiliza os seguintes recursos:

| Recurso              | Endpoint              | Descrição                                      |
| -------------------- | --------------------- | ---------------------------------------------- |
| **Auth**             | `/api/auth`           | Registo, login e perfil (JWT/OAuth 2.0)        |
| **Vehicles**         | `/api/vehicles`       | Veículos (protegido por utilizador)            |
| **Service Types**    | `/api/service-types`  | Tipos de serviço de manutenção                 |
| **Service Records**  | `/api/service-records`| Registos de manutenções realizadas             |
| **Mechanics**        | `/api/mechanics`      | Mecânicos registados                           |

### Relações entre Recursos

- **User -> Vehicles** (1:N) - Um utilizador pode ter múltiplos veículos
- **Vehicle -> Service Records** (1:N) - Um veículo tem múltiplos registos de manutenção
- **Service Type -> Service Records** (1:N) - Um tipo de serviço está em múltiplos registos

---

## Autenticação e Autorização

### OAuth 2.0 (JWT Bearer Token)

A API utiliza JWT (JSON Web Token) como mecanismo de autenticação, seguindo o padrão OAuth 2.0:

1. **Login** (`POST /api/auth/login`) - Retorna um `access_token`
2. **Usar token** - Incluir no header: `Authorization: Bearer <token>`
3. **Autorização** - Utilizador normal só acede aos seus próprios veículos e registos

### Roles

- **admin** - Acede a todos os recursos
- **user** - Acede apenas aos seus próprios veículos e registos de manutenção

### Credenciais de Teste

| Utilizador | Email | Password | Role |
|---|---|---|---|
| Admin | admin@carmaintenance.pt | password123 | admin |
| Gonçalo | goncalo@example.com | password123 | user |
| Maria | maria.santos@example.com | password123 | user |

---

## Endpoints Disponíveis

### Auth
- `POST /api/auth/register` - Registar novo utilizador
- `POST /api/auth/login` - Login (obter access token)
- `GET /api/auth/profile` - Obter perfil (autenticado)

### Vehicles (CRUD - 4 verbos HTTP)
- `GET /api/vehicles` - Listar veículos
- `GET /api/vehicles/:id` - Obter por ID
- `POST /api/vehicles` - Criar novo
- `PUT /api/vehicles/:id` - Atualizar
- `DELETE /api/vehicles/:id` - Eliminar

### Service Types (CRUD)
- `GET /api/service-types` - Listar todos
- `GET /api/service-types/:id` - Obter por ID
- `POST /api/service-types` - Criar novo
- `PUT /api/service-types/:id` - Atualizar
- `DELETE /api/service-types/:id` - Eliminar

### Service Records (CRUD)
- `GET /api/service-records` - Listar registos
- `GET /api/service-records/:id` - Obter por ID
- `POST /api/service-records` - Criar novo
- `PUT /api/service-records/:id` - Atualizar
- `DELETE /api/service-records/:id` - Eliminar

### Mechanics (CRUD)
- `GET /api/mechanics` - Listar todos
- `GET /api/mechanics/:id` - Obter por ID
- `POST /api/mechanics` - Criar novo
- `PUT /api/mechanics/:id` - Atualizar
- `DELETE /api/mechanics/:id` - Eliminar

---

## Tecnologias Utilizadas

- **[Express.js](https://expressjs.com/)** - Framework Node.js para APIs REST
- **[MySQL 8.0](https://www.mysql.com/)** - Sistema de Gestão de Base de Dados
- **[JSON Web Token](https://jwt.io/)** - Autenticação OAuth 2.0
- **[bcryptjs](https://github.com/dcodeIO/bcrypt.js)** - Hashing de passwords
- **[Swagger UI](https://swagger.io/tools/swagger-ui/)** - Documentação OpenAPI 3.0
- **[Docker](https://www.docker.com/)** - Containerização
- **[Postman](https://www.postman.com/)** - Testes de API

---

## Instalação e Execução

### Pré-requisitos

- Docker Engine 20.10+
- Docker Compose 2.0+

### Executar com Docker Compose

```bash
cd src/
docker-compose up -d
```

### Aceder às Aplicações

| Serviço         | URL                            | Descrição                         |
| --------------- | ------------------------------ | --------------------------------- |
| **API REST**    | http://localhost:3000           | Endpoints da API                  |
| **API Docs**    | http://localhost:3000/api-docs  | Documentação OpenAPI 3.0          |
| **MySQL**       | localhost:3310                  | Base de dados                     |

---

## Docker Hub

As imagens Docker estão publicadas em:

- **MySQL:** `inf25dw2g33/mysql:m1`
- **API:** `inf25dw2g33/api:m1`

---

## Collection Postman

Uma collection com **24 requests** está disponível em `src/postman/Car_Maintenance_API.postman_collection.json`.

**Para importar:**
1. Abrir Postman
2. File -> Import
3. Selecionar o ficheiro da collection
4. Executar primeiro "Login (Admin)" ou "Login (User)" para obter o token
5. O token é automaticamente guardado na variável `{{token}}`

---

## Requisitos Implementados

### Obrigatórios
- Arquitetura de serviços REST
- 4 verbos HTTP: GET, POST, PUT, DELETE
- 4 recursos diferentes (Vehicles, ServiceTypes, ServiceRecords, Mechanics)
- Relação 1:N (User->Vehicles, Vehicle->ServiceRecords, ServiceType->ServiceRecords)
- Representações em JSON
- Camada de Autenticação e Autorização (JWT)
- Log do utilizador autenticado na consola
- Documentação OpenAPI 3.0
- MySQL como SGBD
- Node.js com Express como servidor aplicacional
- Collection Postman (24 requests)
- Docker multi-container (2 services: MySQL + API)

### Valorizações
- Framework Express
- OAuth 2.0 (JWT Bearer Token)
- Utilizador autenticado só acede aos seus próprios recursos (veículos e registos)

---

## Equipa

### Grupo 33 - inf25dw2g33

| Nome              | Nº Aluno | GitHub                                               |
| ----------------- | -------- | ---------------------------------------------------- |
| César Ramos       | A035224  | [@devCesarRamos](https://github.com/devCesarRamos)   |
| Gonçalo Cidras    | A046393  | [@devCidras](https://github.com/devCidras)           |
| Jorge Espogeira   | A046409  | [@JorgeEspogeira](https://github.com/JorgeEspogeira) |

**Organização GitHub:** [inf25dw2g33](https://github.com/inf25dw2g33)

**Docker Hub:** [inf25dw2g33](https://hub.docker.com/u/inf25dw2g33)

---

**Desenvolvimento Web II** | **UMAIA** | **2025/26**
