# User Documentation

## What services are provided

This stack provides a fully functional WordPress website, reachable over HTTPS, made of three
parts working together:

- A web server (NGINX) that handles all incoming traffic, encrypted with TLS.
- A WordPress site (running on php-fpm) with two accounts: an administrator and a regular author.
- A database (MariaDB) that stores all the site's content, users, and settings.

## Starting and stopping the stack

From the root of the repository:

- `make` — builds the images (if needed) and starts all three containers in the background.
- `make stop` — stops the containers without deleting them or their data.
- `make start` — resumes containers that were previously stopped.
- `make down` — stops and removes the containers (data in the volumes is preserved).
- `make re` — tears everything down and rebuilds/restarts from scratch.

You can check that containers are up with:
```
make ps
```

## Accessing the website and the admin panel

1. Make sure your domain resolves to your machine. If it doesn't yet:
   ```
   echo "127.0.0.1 rfeghali.42.fr" | sudo tee -a /etc/hosts
   ```
2. Open `https://rfeghali.42.fr` in a browser. Because the TLS certificate is self-signed, your
   browser will show a warning — this is expected; accept/proceed to continue.
3. To reach the WordPress admin dashboard, go to `https://rfeghali.42.fr/wp-admin` and log in with
   the administrator account described below.

## Locating and managing credentials

Credentials are never stored in the codebase in plain sight — they live in the `secrets/` folder
at the root of the repository, which is excluded from git:

- `secrets/db_password.txt` — password of the MariaDB application user.
- `secrets/db_root_password.txt` — password of the MariaDB root user.
- `secrets/credentials.txt` — WordPress administrator and regular user passwords.

The corresponding usernames (not secret) are defined in `srcs/.env`:
`WP_ADMIN_USER`, `WP_USER`, `MYSQL_USER`.

To change a password, edit the relevant file in `secrets/` and recreate the affected container
(e.g. `make down && make up`) — note that WordPress user creation only happens on the very first
run, so changing a password after the site already exists must be done from the WordPress admin
dashboard itself, not by editing the secret file.

## Checking that services are running correctly

- `make ps` (or `docker compose -f srcs/docker-compose.yml ps`) shows the status of each
  container; look for `Up` / `running` / `healthy`.
- `docker compose -f srcs/docker-compose.yml logs -f nginx` (swap the service name for
  `wordpress` or `mariadb`) tails that service's logs live.
- Loading `https://rfeghali.42.fr` in a browser and seeing the WordPress homepage confirms the
  whole chain — NGINX → php-fpm → MariaDB — is working end to end.
- If a container keeps restarting, `docker compose -f srcs/docker-compose.yml logs <service>`
  is the first place to look for the error.
