# 🚀 Nected Platform - Docker Compose Setup

This repository provides Docker Compose files to help you run a local instance of the **Nected Platform** effortlessly.

---

## 📋 Prerequisites

Before you begin, ensure the following are installed:

- [Docker](https://docs.docker.com/engine/installation/)
- [Docker Compose](https://docs.docker.com/compose/install/)

---

### 🔐 License Key
To generate your License Key, please use the link below:
[Get Your License Key](https://www.nected.ai/?license_key=true)

After generating the license key, update its value in nectedvalues/nalanda.env & nectedvalues/vidhaan.env

VIDHAAN_PRE_SHARED_KEY=<<LICENSE_KEY>>

---

## 🛠️ Getting Started

Follow these steps to set up Nected locally using the default configuration (`docker-compose.yml`):

```bash
# Clone the repository
git clone https://github.com/nected/docker-compose.git

# Navigate to the project directory
cd docker-compose

# Pull and Start the containers
docker compose pull
docker compose up -d

# Stop the containers
docker compose down
```

### 🌐 Accessing the Application
Once the services are up:
- Open your browser and go to: http://localhost:3000
- Login credentials:
```
Email: dev@nected.local
Password: dev@Pass123
```

### 🔗 API Access Note
When accessing rule or workflow APIs from other services, use the following endpoint format:
```
http://localhost:8002/
```
**Note** Do not use http://10.10.0.1:8002/

---
## 🧰 Troubleshooting
### ⬆️ Upgrading an existing setup
This release moves to PostgreSQL 17, Elasticsearch 9, Temporal 1.32 and Valkey 8 (in place of Redis 7). A fresh install needs nothing extra. If you already have data from an earlier release, PostgreSQL 17 and Elasticsearch 9 will not start on the old volumes, so upgrade with these steps, run from this folder after pulling the new files:

1. Back up PostgreSQL using the old version:
```
docker compose down
POSTGRES_VERSION=15-alpine docker compose up -d --wait postgres
docker compose exec -T postgres pg_dumpall -U nected > nected-backup.sql
docker compose down
```
2. Recreate the PostgreSQL volume on version 17 and restore the backup. The two `already exists` errors printed for the `nected` role and database are expected.
```
docker volume rm nected-docker_postgres
docker compose up -d --wait postgres
docker compose exec -T postgres psql -U nected -d nected -q < nected-backup.sql
```
3. Take Elasticsearch through 8.19 once (version 9 only accepts data from 8.19 or later):
```
ELASTIC_VERSION=8.19.26 docker compose up -d --wait elasticsearch
```
4. Start everything on the new versions:
```
docker compose up -d
```

Keep `nected-backup.sql` until you have checked your rules and workflows. Valkey starts on a new, empty `nected-docker_valkey` volume; the cache it replaces is rebuilt automatically, and the old volume can be deleted with `docker volume rm nected-docker_redis`.

If you do not need the existing data at all, `docker compose down -v` followed by `docker compose up -d` starts clean instead.

Temporal now runs from `temporalio/server`; the `temporal-setup` service applies its schema (PostgreSQL and Elasticsearch) on every start and exits.

###  🌐 Connecting to Local APIs/Databases
To integrate your local APIs or databases with Nected:
- Use your machine's IP address instead of localhost in API/database connection URLs.
- Example: Use http://192.168.x.x:5000 instead of http://localhost:5000

---
## 🤝 Community & Support
For questions, feedback, or contributions:
- Visit our [documentation](https://docs.nected.ai/)
- Join the conversation on [LinkedIn](https://www.linkedin.com/company/nected-ai/)
- Contact the team via support@nected.ai