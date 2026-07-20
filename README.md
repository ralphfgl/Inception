*This activity has been created as part of the 42 curriculum by rfeghali.*

# Inception

## Description

Inception is a system administration project that consists of building a small, containerized
web infrastructure from scratch using Docker Compose. The goal is to understand how to write
Dockerfiles from first principles (rather than relying on ready-made images), how to orchestrate
several long-running services, and how to isolate credentials, storage, and networking properly.

The stack deployed here serves a WordPress site over HTTPS:

- **NGINX** — the single entry point to the infrastructure, terminating TLS (v1.2/v1.3 only) on port 443.
- **WordPress + php-fpm** — the application layer, with no web server bundled in.
- **MariaDB** — the database layer, storing the WordPress data.

Each service runs in its own container, built from a project-authored Dockerfile on top of a
Debian base image, connected through a dedicated Docker network, and backed by two persistent
Docker volumes (database files and WordPress files).

## Instructions

### Prerequisites

- A Linux virtual machine with Docker Engine and the Docker Compose plugin installed.
- Root/sudo access (to create the data directories and edit `/etc/hosts`).

### Setup

1. Replace every occurrence of `login` in this repository (`Makefile`, `srcs/.env`,
   `srcs/docker-compose.yml`) with your own 42 login.
2. Fill in real, non-default passwords in `secrets/db_password.txt`,
   `secrets/db_root_password.txt`, and `secrets/credentials.txt`. These files are gitignored and
   must never be committed.
3. Point your domain name at your local machine:
   ```
   echo "127.0.0.1 login.42.fr" | sudo tee -a /etc/hosts
   ```
4. Build and start everything:
   ```
   make
   ```
5. Visit `https://login.42.fr` in your browser (accept the self-signed certificate warning).

### Useful commands

| Command      | Effect                                   |
|--------------|-------------------------------------------|
| `make`       | Create data dirs, build images, start stack |
| `make down`  | Stop and remove containers                |
| `make stop`  | Stop containers without removing them     |
| `make start` | Restart previously stopped containers     |
| `make re`    | `down` then `all`                          |
| `make clean` | `down` + prune dangling Docker resources  |
| `make fclean`| `clean` + delete the persisted data on disk |

See `USER_DOC.md` and `DEV_DOC.md` for more detail.

## Resources

- [Docker Compose file reference](https://docs.docker.com/compose/compose-file/)
- [Docker Compose secrets](https://docs.docker.com/compose/how-tos/use-secrets/)
- [NGINX SSL/TLS termination guide](https://nginx.org/en/docs/http/configuring_https_servers.html)
- [WP-CLI documentation](https://wp-cli.org/)
- [MariaDB server system variables](https://mariadb.com/kb/en/server-system-variables/)
- [Best practices for writing Dockerfiles](https://docs.docker.com/build/building/best-practices/)
- [Understanding PID 1 in containers](https://www.docker.com/blog/what-you-need-to-know-about-init-systems-and-containers/)

**Use of AI:** an AI assistant (Claude) was used to scaffold the initial project structure —
the Makefile, Dockerfiles, docker-compose.yml, service configuration files (nginx.conf, my.cnf,
www.conf), and the entrypoint shell scripts for MariaDB and WordPress — and to draft this set of
documentation files. All generated code was reviewed, adapted to the subject's constraints (own
login, secrets handling, no `latest` tags, PID 1 correctness), and tested manually before submission.

## Project description: Docker and design choices

This project is built entirely on Docker Compose, with one Dockerfile per service, and no
pulled pre-built images other than the base `debian` image. The services communicate over a
single user-defined bridge network (`inception`), with only NGINX exposing a port to the host
(443). WordPress and MariaDB are only reachable from within that network.

### Virtual Machines vs Docker

A VM virtualizes an entire machine, including its own kernel, which makes it heavier to boot,
slower to provision, and larger on disk, but very strongly isolated from the host and other VMs.
A Docker container instead shares the host kernel and only packages the application and its
dependencies, which makes it far lighter and faster to start, at the cost of a thinner isolation
boundary. This project explicitly asks for one container per service rather than one VM per
service, since the goal is process-level isolation and fast, reproducible builds rather than
full hardware-level virtualization.

### Secrets vs Environment Variables

Environment variables (as set in `.env` and passed via `env_file`) are readable by anything that
can inspect the container's process environment or `docker inspect` output, and they end up in
image layer history if ever baked in at build time. Docker secrets are instead mounted as files
under `/run/secrets/` inside the container at runtime only, are never part of the image, and are
not exposed through `docker inspect`. For that reason, this project uses plain environment
variables for non-sensitive configuration (database name, usernames, domain name) and Docker
secrets for anything sensitive (database passwords, WordPress admin/user passwords).

### Docker Network vs Host Network

With `network: host`, a container shares the host's network namespace directly: no isolation, no
per-service DNS name, and a real risk of port collisions. A user-defined Docker network (used
here) instead gives each container its own network namespace, automatic DNS resolution by
service name (e.g. `wordpress` resolves to the WordPress container from NGINX's config), and
lets us expose only the one port that needs to be public (NGINX's 443), keeping MariaDB and
php-fpm unreachable from outside the Docker network entirely.

### Docker Volumes vs Bind Mounts

A bind mount maps an arbitrary host path directly into a container, with permissions and
existence entirely managed by the user outside Docker. A Docker volume is managed by the Docker
daemon itself, has a defined lifecycle independent of any specific container, and is easier to
back up, migrate, or share cleanly between containers. This project uses named volumes
(`wordpress_files`, `mariadb_data`) configured with the `local` driver and bind-mount-style
`driver_opts`, so the data is still physically stored at a predictable host path
(`/home/login/data/...`) as required by the subject, while still being managed through Docker's
volume API.
