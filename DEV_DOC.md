# Developer Documentation

## Setting up the environment from scratch

### Prerequisites

- Linux VM.
- Docker Engine + Docker Compose plugin.
- `make`.

### Configuration files to edit before first build

1. **`srcs/.env`** — non-sensitive configuration: `DOMAIN_NAME`, `LOGIN`, `MYSQL_DATABASE`,
   `MYSQL_USER`, `WP_TITLE`, `WP_ADMIN_USER`, `WP_ADMIN_EMAIL`, `WP_USER`, `WP_USER_EMAIL`.
   Note `WP_ADMIN_USER` must not
   contain the substring `admin`/`administrator`.
2. **`secrets/db_password.txt`**, **`secrets/db_root_password.txt`**,
   **`secrets/credentials.txt`** — real passwords, one per file (the credentials file uses
   `KEY=VALUE` lines for `WP_ADMIN_PASSWORD` and `WP_USER_PASSWORD`). These are mounted into
   containers at runtime via Docker secrets (`/run/secrets/<name>`) and are gitignored.
3. **`Makefile`** — host data directory must match the docker-compose.yml file

## Building and launching with the Makefile and Docker Compose

The Makefile is a thin wrapper around Docker Compose:

```
make          # mkdir data dirs, docker compose up -d --build
make down     # docker compose down
make re       # down, then rebuild + up again
```

Directly, the equivalent Compose invocation is:
```
docker compose -f srcs/docker-compose.yml --env-file srcs/.env up -d --build
```

Each service builds from its own Dockerfile under `srcs/requirements/<service>/`:

- `requirements/nginx/Dockerfile` — installs NGINX on Debian, generates a self-signed TLS cert at
  build time (using the `DOMAIN_NAME` build arg), and copies in `conf/nginx.conf`.
- `requirements/mariadb/Dockerfile` — installs MariaDB server, copies in `conf/my.cnf`, and uses
  `tools/init_db.sh` as its entrypoint (PID 1).
- `requirements/wordpress/Dockerfile` — installs php-fpm 8.2 + extensions, downloads WordPress
  core and wp-cli, copies in `conf/www.conf`, and uses `tools/wp_setup.sh` as its entrypoint.

Both `init_db.sh` and `wp_setup.sh` perform one-time setup (creating the database/users, or
installing WordPress) only the first time they detect an empty/uninitialized volume, then
`exec` the real long-running process (`mysqld`, `php-fpm8.2 -F`) so that process becomes PID 1 —
this is what makes `docker stop` and automatic restarts (`restart: unless-stopped`) behave
correctly, instead of relying on a wrapper loop.

## Managing containers and volumes

Common Compose commands (from `srcs/`, or with `-f srcs/docker-compose.yml` from the root):

```
docker compose ps                       # list container status
docker compose logs -f <service>        # follow logs for one service
docker compose exec wordpress bash      # shell into a running container
docker compose exec mariadb mysql -u root -p
docker compose restart <service>        # restart a single service
docker compose down                     # stop + remove containers (volumes kept)
docker volume ls                        # list Docker-managed volumes
docker volume inspect srcs_mariadb_data # see the underlying mountpoint
```

## Where data is stored and how it persists

Two named volumes are declared in `srcs/docker-compose.yml`, both using the `local` driver with
bind-mount-style `driver_opts`, so they are Docker-managed but physically backed by fixed host
paths:

- `wordpress_files` → `/home/rfeghali/data/wordpress` — WordPress core files, themes, plugins,
  uploads. Mounted into both the `nginx` container (read for serving static files) and the
  `wordpress` container (read/write for php-fpm).
- `mariadb_data` → `/home/rfeghali/data/mariadb` — MariaDB's full data directory. Mounted only
  into the `mariadb` container.

Because these are Docker volumes rather than ephemeral container filesystems, the data survives
`docker compose down`, container recreation, and image rebuilds — it is only removed if the
volume itself is deleted (e.g. via `make fclean`, which also deletes the host-side data
directory) or with `docker volume rm`.
