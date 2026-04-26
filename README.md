# 🚀 DevOps Capstone Project

**End-to-End DevOps Pipeline for a Node.js Web Application**

A production-ready Node.js web application with a complete CI/CD pipeline using Jenkins, Docker containerization, AWS EC2 deployment, and real-time monitoring with Prometheus & Grafana.

---

## 📋 Table of Contents

- [Architecture Overview](#-architecture-overview)
- [Tech Stack](#-tech-stack)
- [Project Structure](#-project-structure)
- [Setup Instructions](#-setup-instructions)
- [CI/CD Pipeline Flow](#-cicd-pipeline-flow)
- [Monitoring Setup](#-monitoring-setup)
- [Automation Scripts](#-automation-scripts)
- [API Endpoints](#-api-endpoints)

---

## 🏗 Architecture Overview

```
Developer → GitHub → Jenkins (EC2) → Docker Hub → App EC2 → Prometheus/Grafana
```

**Flow:**
1. Developer pushes code to **GitHub**
2. **Jenkins** (running on EC2) triggers automatically on commit
3. Jenkins installs dependencies, runs tests, builds a **Docker** image
4. Image is pushed to **Docker Hub**
5. Jenkins SSHs into the **App EC2** server and deploys the container
6. **Prometheus** scrapes metrics from the app and Node Exporter
7. **Grafana** visualizes the metrics on dashboards
8. **Cron jobs** handle automated backups and log cleanup

---

## 🛠 Tech Stack

| Layer | Tool |
|---|---|
| Source Control | Git + GitHub |
| CI/CD | Jenkins on AWS EC2 |
| Application | Node.js + Express.js |
| Containerization | Docker + Docker Hub |
| Infrastructure | AWS EC2 (Ubuntu) |
| Monitoring | Prometheus + Grafana + Node Exporter |
| Scripting & Jobs | Bash + Cron |

---

## 📁 Project Structure

```
DevOps-Capstone-Project/
├── src/
│   ├── server.js              # Entry point
│   ├── app.js                 # Express application
│   ├── middleware/
│   │   └── metrics.js         # Prometheus metrics middleware
│   ├── utils/
│   │   └── logger.js          # Winston logger
│   ├── views/
│   │   ├── index.ejs          # Main page template
│   │   └── 404.ejs            # Error page
│   └── public/
│       └── css/
│           └── style.css      # Application styles
├── tests/
│   └── app.test.js            # Jest test suite
├── monitoring/
│   ├── prometheus/
│   │   └── prometheus.yml     # Prometheus config
│   └── grafana/
│       └── provisioning/
│           └── datasources/
│               └── datasource.yml
├── scripts/
│   ├── backup.sh              # Automated backup script
│   ├── log-cleanup.sh         # Log rotation script
│   ├── deploy.sh              # Deployment script
│   └── crontab                # Cron job definitions
├── Dockerfile                 # Multi-stage Docker build
├── .dockerignore
├── docker-compose.yml         # Full stack with monitoring
├── Jenkinsfile                # CI/CD pipeline definition
├── package.json
└── README.md
```

---

## 🚀 Setup Instructions

### Prerequisites

- Node.js 20+
- Docker & Docker Compose
- Git

### Run Locally

```bash
# Clone the repository
git clone https://github.com/salistack/DevOps-Capstone-Project.git
cd DevOps-Capstone-Project

# Install dependencies
npm install

# Start development server
npm run dev

# Run tests
npm test
```

The app runs at: **http://localhost:3000**

### Run with Docker

```bash
# Build and run
docker build -t salistack/devops-capstone-app .
docker run -d -p 3000:3000 --name devops-capstone-app salistack/devops-capstone-app

# Or use Docker Compose (includes monitoring)
docker-compose up -d
```

| Service | URL |
|---|---|
| Application | http://localhost:3000 |
| Prometheus | http://localhost:9090 |
| Grafana | http://localhost:3001 (admin / admin123) |
| Node Exporter | http://localhost:9100 |

---

## 🔄 CI/CD Pipeline Flow

The Jenkins pipeline (`Jenkinsfile`) automates the full delivery process:

```
┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐   ┌──────────┐
│ Checkout │ → │ Install  │ → │  Test    │ → │  Build   │ → │  Push    │ → │ Deploy   │
│   Code   │   │  Deps    │   │  Suite   │   │  Docker  │   │  to Hub  │   │  to EC2  │
└──────────┘   └──────────┘   └──────────┘   └──────────┘   └──────────┘   └──────────┘
```

**Pipeline stages:**
1. **Checkout** – Clones the code from GitHub
2. **Install Dependencies** – Runs `npm ci`
3. **Run Tests** – Executes Jest test suite with coverage
4. **Build Docker Image** – Multi-stage Docker build
5. **Push to Docker Hub** – Pushes tagged image
6. **Deploy to EC2** – SSH into server, pull image, restart container

### Jenkins Setup on EC2

```bash
# Install Jenkins on Ubuntu EC2
sudo apt update
sudo apt install -y openjdk-17-jdk
curl -fsSL https://pkg.jenkins.io/debian-stable/jenkins.io-2023.key | sudo tee /usr/share/keyrings/jenkins-keyring.asc
echo deb [signed-by=/usr/share/keyrings/jenkins-keyring.asc] https://pkg.jenkins.io/debian-stable binary/ | sudo tee /etc/apt/sources.list.d/jenkins.list
sudo apt update && sudo apt install -y jenkins
sudo systemctl start jenkins

# Install Docker on Jenkins server
sudo apt install -y docker.io
sudo usermod -aG docker jenkins
sudo systemctl restart jenkins
```

### Required Jenkins Credentials
- `dockerhub-credentials` – Docker Hub username/password
- `app-server-ssh-key` – SSH key for App EC2 server

---

## 📊 Monitoring Setup

### Prometheus
Scrapes metrics from:
- **Application** (`/metrics` endpoint) – HTTP request count, duration, Node.js memory
- **Node Exporter** – CPU, memory, disk, network

### Grafana
- Auto-provisioned Prometheus datasource
- Default login: `admin` / `admin123`
- Import dashboard ID **1860** for Node Exporter

---

## 🤖 Automation Scripts

| Script | Schedule | Description |
|---|---|---|
| `backup.sh` | Daily 2:00 AM | Archives logs, captures Docker logs, rotates old backups |
| `log-cleanup.sh` | Daily 3:00 AM | Deletes logs > 7 days, truncates oversized files |
| `deploy.sh` | On demand | Pulls image, swaps container, verifies health |

```bash
# Install cron jobs
crontab scripts/crontab

# Verify
crontab -l
```

---

## 🔗 API Endpoints

| Endpoint | Method | Description |
|---|---|---|
| `/` | GET | Main dashboard page |
| `/health` | GET | Health check (JSON) |
| `/api/info` | GET | Application info (JSON) |
| `/metrics` | GET | Prometheus metrics |

---

## 📝 License

MIT License
