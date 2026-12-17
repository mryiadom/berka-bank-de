# Stage 2: Postgres in Docker (Berka source system)

Docker is the box Postgres runs in. Flow: CSV → Postgres (in Docker) → GCS → BigQuery → dbt.

## 1. Check Docker works
Open Docker Desktop first (wait for "Engine running").
```bash
docker --version   # prints the installed Docker version
docker ps          # lists running containers (Supabase ones belong to bala-fc-app: ignore)
```

## 2. Start Postgres in a container (first time only)
```bash
docker run -d --name berka-postgres \
  -e POSTGRES_USER=berka \
  -e POSTGRES_PASSWORD=<my-password> \
  -e POSTGRES_DB=berka \
  -p 5432:5432 \
  -v berka-pgdata:/var/lib/postgresql/data \
  postgres:16
```
- `docker run`: makes a container from an image (downloads the image if missing)
- `-d`: runs in the background
- `--name berka-postgres`: container name, used in every later command
- `-e`: settings for the image (user, password, database to create); listed on the Docker Hub postgres page
- `-p 5432:5432`: Mac port : container port, so tools on my Mac can connect
- `-v berka-pgdata:...`: named volume, so data survives stops and restarts
- `postgres:16`: image name : version tag

## 3. Connect with psql
```bash
docker exec -it berka-postgres psql -U berka -d berka
```
- `docker exec -it`: runs a command inside the running container, interactively
- `psql -U berka -d berka`: Postgres terminal client, as user berka, on database berka
```sql
\conninfo   -- shows which database/user I'm connected as
\q          -- quit psql
```

## 4. Create the raw schema (once)
```sql
CREATE SCHEMA raw;   -- schema = folder of tables, like a BigQuery dataset
\dn                  -- list schemas: should show public and raw
```
Postgres `berka.raw.account` ≈ BigQuery `berka-bank-de.berka_raw.account`

## Everyday commands
```bash
docker start berka-postgres   # start it again (data is kept)
docker stop berka-postgres    # stop it (data is kept in berka-pgdata)
docker ps                     # is it running?
```

## Next
Write `infrastructure/postgres/01_create_raw_tables.sql` (district, account with PK/FK), then run:
```bash
docker exec -i berka-postgres psql -U berka -d berka < infrastructure/postgres/01_create_raw_tables.sql
```
