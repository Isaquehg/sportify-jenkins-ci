# Sportify — Jenkins CI Pipeline & Containerized DevOps Stack

![Jenkins](https://img.shields.io/badge/Jenkins-LTS%20Pipeline-D24939?logo=jenkins&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-Custom%20Image-2496ED?logo=docker&logoColor=white)
![Docker Compose](https://img.shields.io/badge/Docker%20Compose-Multi--Container-2496ED?logo=docker&logoColor=white)
![NestJS](https://img.shields.io/badge/NestJS-TypeScript-E0234E?logo=nestjs&logoColor=white)
![MongoDB](https://img.shields.io/badge/MongoDB-Mongoose-47A248?logo=mongodb&logoColor=white)
![Jest](https://img.shields.io/badge/Jest-E2E%20%2B%20JUnit-C21325?logo=jest&logoColor=white)
![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)

A hands-on **DevOps & Continuous Integration (CI)** project built in **2024** demonstrating custom CI runner image engineering, multi-container orchestration with **Docker Compose**, declarative **Jenkins** pipelines (`Jenkinsfile`), automated **E2E testing with JUnit XML artifact archiving**, and build notifications—backing **Sportify**, a **NestJS + MongoDB** REST API for organizing sports events.

> **Custom Docker Hub Image:** [`isaquehg/jenkins_yarn_mailutils`](https://hub.docker.com/r/isaquehg/jenkins_yarn_mailutils)

---

## Table of Contents

- [DevOps & Infrastructure Architecture](#devops--infrastructure-architecture)
- [Jenkins CI Pipeline (`Jenkinsfile`)](#jenkins-ci-pipeline-jenkinsfile)
- [Custom Jenkins Image (`Dockerfile`)](#custom-jenkins-image-dockerfile)
- [Application Overview — Sportify API](#application-overview--sportify-api)
- [Tech Stack](#tech-stack)
- [API Routes](#api-routes)
- [Repository Structure](#repository-structure)
- [Getting Started](#getting-started)
- [Future Improvements](#future-improvements)
- [License](#license)

---

## DevOps & Infrastructure Architecture

The environment runs as a **multi-container Docker Compose stack** connecting a custom-built Jenkins controller/runner, MongoDB, and Mongo Express over an isolated Docker bridge network (`mongo-network`):

```mermaid
flowchart LR
    subgraph Registry["Container Registry"]
        DH["Docker Hub<br/>isaquehg/jenkins_yarn_mailutils<br/>(Jenkins LTS + Node 20 + Yarn + mailutils)"]
    end

    subgraph Compose["Docker Compose Host (mongo-network)"]
        JENKINS["jenkins_yarn_mailutils<br/>Ports: 8080 (UI), 50000 (Agent)<br/>Volume: ./jenkins_compose"]
        MONGO[("mongodb<br/>Port: 27017<br/>Volume: ./volumes")]
        EXPRESS["mongo-express<br/>Web DB Admin UI<br/>Port: 8081"]
    end

    subgraph Pipeline["Declarative Jenkinsfile Stages"]
        S1["1. Test<br/>yarn install + yarn test:e2e<br/>(Jest + Supertest → JUnit XML)"]
        S2["2. Build<br/>nest build<br/>(TypeScript → dist/)"]
        S3["3. Notification<br/>scripts/email.sh<br/>(mailutils alert)"]
    end

    DH -. "pull image" .-> JENKINS
    JENKINS --> S1 --> S2 --> S3
    S1 <-- "MONGO_URL (E2E DB ops)" --> MONGO
    EXPRESS <-- "Admin Inspection" --> MONGO
```

---

## Jenkins CI Pipeline (`Jenkinsfile`)

Every pipeline execution automates validation, compilation, reporting, and alerting in three sequential stages:

1. **Stage 1 — `Test` (Automated E2E Verification & Reporting)**:
   - Installs dependencies (`yarn install`) and executes the Jest + Supertest end-to-end test suite (`yarn test:e2e`) covering user registration, JWT authentication, and full sports-event lifecycle endpoints against the networked MongoDB container.
   - Generates structured JUnit XML reports via `jest-junit` (`sportify/test/e2e-reports/report.xml`) and archives them using Jenkins `archiveArtifacts`.
2. **Stage 2 — `Build` (Application Packaging)**:
   - Compiles the NestJS TypeScript application (`yarn build` / `nest build`) to verify type safety and produce the runnable production bundle.
3. **Stage 3 — `Notification` (Build Status Alerting)**:
   - Runs [`scripts/email.sh`](scripts/email.sh) using `mailutils` to send automated email notifications to the configured recipient (`NOTIFICATION_EMAIL`).

---

## Custom Jenkins Image (`Dockerfile`)

To guarantee deterministic builds without installing runtime toolchains on every pipeline run, the repository defines a custom Docker image published to Docker Hub (`isaquehg/jenkins_yarn_mailutils`):

- **Base Image**: `jenkins/jenkins:lts`
- **Pinned Runtime**: Node.js `v20.11.1` installed and set as default via **NVM** (`v0.39.0`)
- **Package Manager**: **Corepack** activating Yarn `v1.22.22`
- **Alerting Utility**: `mailutils` pre-installed for shell-based pipeline email notifications

---

## Application Overview — Sportify API

**Sportify** is a RESTful API built with **NestJS (TypeScript)** and **MongoDB (Mongoose)** that helps users discover sports partners and manage group matches:

- **Global JWT Security**: Protects all routes by default via a global `APP_GUARD` ([`AuthGuard`](sportify/src/auth/auth.guard.ts)) with an explicit `@SkipAuth()` decorator for public registration and login endpoints, plus **BCrypt** password hashing.
- **Event & Participant Management**: Supports creating geo-located sports events (GeoJSON `Point`), browsing open events overall or by sport, registering/unregistering participants with capacity tracking (`maxParticipants`), and closing events.
- **Automated & Manual QA**: Ships with both automated Jest + Supertest E2E specs (`sportify/test/`) and an importable Postman collection (`tests/sportify_integration_tests.postman_collection.json`).

---

## Tech Stack

| Category | Technologies |
| :--- | :--- |
| **CI/CD & Automation** | Jenkins (Declarative `Jenkinsfile`), Bash (`scripts/email.sh`), `mailutils` |
| **Containers & Orchestration** | Docker (Custom Jenkins Image on Docker Hub), Docker Compose |
| **Back-end Framework** | NestJS 10, TypeScript 5, Node.js 20, Yarn |
| **Database & Tooling** | MongoDB, Mongoose, Mongo Express |
| **Security** | JWT (`@nestjs/jwt`), BCrypt, Global NestJS `AuthGuard` |
| **Testing & Reporting** | Jest, Supertest, `jest-junit` (XML Reports), Postman |

---

## API Routes

| Method | Endpoint | Auth | Description |
| :--- | :--- | :---: | :--- |
| `POST` | `/auth/register` | Public | Register a new user account |
| `POST` | `/auth/login` | Public | Authenticate user and return a JWT Bearer token |
| `GET` | `/` | Bearer | Authenticated health / greeting endpoint |
| `POST` | `/event/create` | Bearer | Create a new sports event with GeoJSON location and capacity |
| `GET` | `/event/open` | Bearer | List all open sports events |
| `GET` | `/event/open/:sport` | Bearer | List open events filtered by sport |
| `GET` | `/event/:id` | Bearer | Retrieve details of a specific event |
| `POST` | `/event/:id/register` | Bearer | Register a user as a participant in an event |
| `POST` | `/event/:id/unregister` | Bearer | Remove a user from an event |
| `POST` | `/event/:id/close` | Bearer | Close an open event |

---

## Repository Structure

```text
.
├── Dockerfile                          # Custom Jenkins LTS + Node 20 + Yarn + mailutils image
├── Jenkinsfile                         # 3-stage declarative CI pipeline (Test → Build → Notification)
├── docker-compose.yaml                 # Orchestrates Jenkins, MongoDB, and Mongo Express
├── scripts/
│   └── email.sh                        # Post-build email notification script
├── tests/
│   └── sportify_integration_tests.postman_collection.json
└── sportify/                           # NestJS + TypeScript + Mongoose REST API
    ├── src/
    │   ├── auth/                       # JWT module, AuthGuard, @SkipAuth decorator
    │   ├── event/                      # Sports event schema, service, controller
    │   └── user/                       # User schema, service, controller
    └── test/                           # Jest + Supertest E2E suites & JUnit reporter config
```

---

## Getting Started

### 1. Launch the Jenkins & MongoDB Stack with Docker Compose

```bash
docker compose up -d
```

- **Jenkins UI**: `http://localhost:8080`
- **Mongo Express UI**: `http://localhost:8081`
- **MongoDB**: `mongodb://localhost:27017`

*(To rebuild the custom Jenkins image locally instead of pulling from Docker Hub: `docker build -t isaquehg/jenkins_yarn_mailutils .`)*

### 2. Run the Sportify API & E2E Tests Locally

```bash
cd sportify
yarn install

export MONGO_URL="mongodb://root:root@localhost:27017/sportify?authSource=admin"
export JWT_SECRET="replace-with-a-strong-local-secret"

# Start API in watch mode (port 3000)
yarn start:dev

# Run E2E test suite and generate JUnit XML report
yarn test:e2e
```

---

## Future Improvements

- **Container Security Hardening**: Drop `privileged: true` and `user: root` from the Jenkins container by using ephemeral Jenkins build agents (Docker-outside-of-Docker or Kubernetes agents) and multi-stage non-root images.
- **Dedicated Runtime Container & CD Stage**: Add a multi-stage `Dockerfile` for the NestJS `sportify` service, publish versioned images on successful builds, and extend the `Jenkinsfile` with a Continuous Deployment stage.
- **Secrets & Environment Management**: Move MongoDB credentials, `JWT_SECRET`, and `NOTIFICATION_EMAIL` into `.env` files / Jenkins Credentials Store, and add a `post { always / failure }` block with `junit` test-result publishing.
- **Quality & Supply-Chain Gates**: Add ESLint, unit-test coverage thresholds, and container vulnerability scanning (Trivy) before image promotion.

---

## License

This project is licensed under the MIT License — see [LICENSE](LICENSE) for details.
