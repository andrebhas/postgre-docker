# PostgreSQL Docker Infrastructure

A highly configurable Docker-based PostgreSQL infrastructure managed via a `.env` file. Designed to be used in both *Development* and *Production* environments, with persistent data storage and Makefile automation scripts.

## Key Features
- **Fully Configurable**: All parameters (PostgreSQL version, ports, credentials, etc.) are configured through the `.env` file.
- **Persistent Data**: Uses Docker Volumes to ensure data is secure and not lost when the container is restarted or removed.
- **Easy Initialization**: Supports the `init/` directory for automatic initial database structure setup.
- **Makefile Automation**: A collection of `make` commands to simplify daily operations, from starting the database to backup and restoration.

## Requirements
- Docker
- Docker Compose
- Make (optional, but highly recommended)

## Usage Instructions

### 1. Initial Configuration & Setup
The easiest way to get started is by running the setup command:
```bash
make setup
```
This command will automatically:
1. Copy `.env.example` to `.env` (if it doesn't exist).
2. Start the PostgreSQL container in the background.
3. Print out the connection details and credentials.

If you need custom configurations, you can edit the `.env` file and run `make setup` again, or restart the container with `make up`.

### 2. Environment Guide (Dev vs Prod)
Settings can be adjusted for different environments via `.env`:

**For Development (Dev):**
- Use a newer/lighter PostgreSQL image tag (e.g., `POSTGRES_VERSION=16.14-alpine`).
- Use `RESTART_POLICY=no` to save local machine resources when Docker restarts.
- The port can be published publicly for access via DBeaver / PGAdmin (`POSTGRES_PORT=5432`).

**For Production (Prod):**
- Pin the PostgreSQL version to a very specific tag (e.g., `POSTGRES_VERSION=16.14-alpine`) to prevent accidental updates.
- Use a long and strong password (`POSTGRES_PASSWORD`).
- Use `RESTART_POLICY=unless-stopped` or `always` so it automatically runs if the server restarts.
- If the database is only accessed by applications within the same Docker Network, you can remove the `ports` block from `docker-compose.yml` for security so the port is not exposed to the public internet.

### 3. Database Initialization (Optional)
If you need SQL scripts (such as table creation, schemas, or initial data seeding) to run automatically when PostgreSQL is created for the first time (when the volume is still empty), place your `.sql` files in the `init/` folder. These scripts are executed automatically.

### 4. Makefile Command List
It is highly recommended to use the provided Makefile commands for operations:

- `make setup`: Initialize `.env` from template and start the database, showing connection info.
- `make up`: Start the PostgreSQL container in the background (detached).
- `make rebuild`: Recreate the container to instantly apply any new changes made in the `.env` file.
- `make down`: Stop and remove the container (data remains safe).
- `make logs`: View live PostgreSQL logs.
- `make ps`: View the status of running containers.
- `make psql`: Access the `psql` console directly from the terminal.
- `make backup`: Create a backup of the entire database inside the `backups/` folder (auto-generates timestamped filename).
- `make restore FILE=backups/filename.sql`: Restore data and tables from a specific backup file.
- `make clean`: Stop the container **AND REMOVE THE VOLUME/DATA** (Warning: All data will be deleted).

## Troubleshooting
- **Error: port is already allocated**: The port you specified in `POSTGRES_PORT` is being used by another application (possibly a local PostgreSQL installation). Change it in `.env`, for example, to `5433`.
- **Database not initializing from init/ folder**: Make sure the PostgreSQL volume is dropped/removed first (`make clean`) because the `init/` scripts only run if the database is completely empty for the very first time.
