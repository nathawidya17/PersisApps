# PersisApps

## Development

Run `npm ci` and `npm run dev`, then open <http://localhost:3000>. Configure a development database and Supabase project before using database or upload features.

## Publish release images

In **Settings → Secrets and variables → Actions → Variables**, configure:

| Repository variable | Requirement |
| --- | --- |
| `NEXT_PUBLIC_SUPABASE_URL` | Required: real `https://<project-ref>.supabase.co` project URL. |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Required: the project's public publishable key or legacy `anon` key, never the service-role key. |
| `NEXT_PUBLIC_BANK_NAME`, `NEXT_PUBLIC_ACCOUNT_NUMBER`, `NEXT_PUBLIC_ACCOUNT_HOLDER`, `NEXT_PUBLIC_REGISTRATION_FEE` | Optional: leave unset to keep the app defaults. Confirm all payment details with the owner. |

These variables are public and baked into the application image at build time. Changing them requires rebuilding; database credentials, `JWT_SECRET`, and `SUPABASE_SERVICE_ROLE_KEY` belong only on the VPS at runtime.

Once ready, push a version tag such as `v1.2.3` on a reviewed `main` commit, or run **Actions → Publish container images → Run workflow** from `main` (or a version tag). The workflow publishes `linux/amd64` images under the repository's **Packages** section:

- `ghcr.io/nathawidya17/persisapps` (app)
- `ghcr.io/nathawidya17/persisapps-migrate` (one-off migrator)

Both receive `sha-<full-commit-sha>` and, for version-tag runs, the version tag. Use only a pair from a successful run: pushing two packages is not atomic. There is no `latest` tag. Both SHA and version tags can be overwritten, including on a rebuild with changed variables; record both `sha256` digests from the push log and prefer `image@sha256:...` for deployment and rollback.

The release workflow uses `GITHUB_TOKEN` with `contents: read` and `packages: write`. The owner should check that both packages are linked to this repository and that it has write access under **Package settings → Manage Actions access** if publishing to an existing package fails. Packages can stay private even though the repo is public; change the visibility of each package only if anonymous pulls are intended. See [GHCR visibility and authentication](https://docs.github.com/en/packages/working-with-a-github-packages-registry/working-with-the-container-registry).

## Single-server deployment

Run the commands from the deployment checkout with Docker Engine and Compose v2. On the current VPS the deploy user must use `sudo` for Docker; omit `sudo` on local systems where Docker already works without it. Keep the Compose project name (`persis`) stable: it prefixes the network and the MySQL and Caddy volumes. Use a current Docker Engine (28 or newer) for loopback-only publishing.

**Keep this stack private for now.** The current middleware checks admin pages, not `/server/api/admin/*`, and some admin handlers read or change data without checking authentication. Fix and verify API authorization before opening the public listener or loading real data. Also verify Supabase Storage access to student documents and payment proofs; the upload handlers generate public URLs.

### 1. Configure the environment and image

```sh
(umask 077; cp -n .env.example .env)
chmod 600 .env
sudo docker compose config --quiet
```

- **Images and Compose:** In `.env`, set `APP_IMAGE` and `MIGRATION_IMAGE` to the app and migrator from the same successful `linux/amd64` release (prefer paired digests), or to local tags built from the same checkout. Keep both references on their own unquoted line. Leave `APP_BIND_IP=127.0.0.1` and `APP_DOMAIN=http://localhost` during private verification. Only Caddy publishes host ports; it reaches `app:3000`, and Prisma reaches `mysql:3306`.
- **MySQL:** Set `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_ROOT_PASSWORD`. Use distinct, strong passwords (e.g. `openssl rand -hex 32` for each). The image creates the database and a non-root user with grants on that database only. Initialization values apply to an empty volume; editing `.env` does **not** rotate existing accounts. Root credentials are not passed to the app or migrator.
- **App runtime:** Set `DATABASE_URL` to match the MySQL user and database, with host `mysql`. URL-encode special characters in URL components, not in `MYSQL_PASSWORD`. Keep `?connection_limit=2` as a starting point: the app has several Prisma clients, each with its own pool. Generate a separate `JWT_SECRET` (e.g. `openssl rand -hex 32`); never use the app's fallback in production. `SUPABASE_SERVICE_ROLE_KEY` is optional and server-only. If omitted, uploads use the baked anon key and need compatible policies on `ppdb_uploads`.

For private GHCR packages only, log in as the Docker client used on the VPS. Use a GitHub account with access to both packages and a **classic PAT** with `read:packages` (authorize SSO if applicable). Enter it at the password prompt rather than putting it in `.env` or command history:

```sh
sudo docker login ghcr.io -u YOUR_GITHUB_USERNAME
```

For a disposable local build, use dummy public values and the default local image references in `.env.example`. Run builds off the VPS (the app build installs dependencies and fetches fonts). On a local ARM machine, omit `--platform linux/amd64` for native-only test images:

```sh
docker build --platform linux/amd64 -t persis-app:local \
  --build-arg NEXT_PUBLIC_SUPABASE_URL=https://example.invalid \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY=local-smoke-anon-key .
docker build --platform linux/amd64 --target migrate -t persis-migrate:local .
```

### 2. Pull matching images, migrate, and start privately

For GHCR releases, pull both configured references before starting or updating (skip for local images already loaded on the Docker host):

```sh
sudo docker compose pull app
sudo docker pull "$(grep -m1 '^MIGRATION_IMAGE=' .env | cut -d= -f2-)"
```

Start MySQL, then run the one-off migrator explicitly:

```sh
sudo docker compose up -d --wait mysql
(
  set -eu
  db_env=$(grep -m1 '^DATABASE_URL=.' .env)
  migration_ref=$(grep -m1 '^MIGRATION_IMAGE=.' .env)
  printf '%s\n' "$db_env" | sudo docker run --rm -i --pull=never \
    --network persis_default --env-file /dev/stdin "${migration_ref#*=}"
)
```

Start the stack with `sudo docker compose up -d --wait` **only if the migration succeeds**. The migrator runs `prisma migrate deploy` using the lockfile-pinned CLI and `prisma/migrations/`. Only the unquoted `DATABASE_URL=...` line is sent to it; this does not depend on `sudo` preserving shell variables. For a custom project name, use it consistently in all Compose commands and replace `persis_default` with `<project>_default`. The app does not migrate or seed on startup. Re-running `migrate deploy` applies pending migrations only; the initial migration targets a fresh database, not an existing unmanaged schema.

The migration creates no accounts or master data. The owner must provision the first `tb_users` row through a trusted administrative process: name, unique email, phone, `role=admin`, and a bcrypt hash of an owner-controlled password (never store plaintext). The owner must also configure active `tb_jenis_pembayaran` records with the approved names and amounts for re-enrollment and billing, and confirm the displayed registration fee and bank details.

**MySQL sizing:** Keep the InnoDB buffer pool at 128 MiB (the usual MySQL default, pinned here so it stays small). Cap connections at 40 instead of the default 151 to limit concurrent per-session allocations on a shared 2 GB host. Expire binary logs after seven days instead of 30 to reduce disk growth on the 30 GB disk; this is time-based retention, not a disk quota or a backup. Check memory, swap, disk and connection usage under real load before tuning.

### 3. Verify privately, then plan cutover

```sh
sudo docker compose run --rm --no-deps -T caddy \
  caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
sudo docker compose ps
curl --fail http://localhost/client/user/landingPage
```

Use dummy credentials and a separate project name for a disposable test. For verification on a remote host, keep the loopback bind and forward port 80 with `ssh -N -L 8080:127.0.0.1:80 user@host`, then browse to <http://localhost:8080>. The HTTP check does not verify production secure-cookie behavior. For a private TLS smoke test on the Docker host, keep the loopback bind and trust Caddy's local CA only for the test request:

```sh
# In .env, temporarily set APP_BIND_IP=127.0.0.1 and APP_DOMAIN=localhost.
sudo docker compose up -d --wait --no-deps --force-recreate caddy
ca=$(mktemp)
sudo docker compose exec -T caddy cat /data/caddy/pki/authorities/local/root.crt > "$ca"
curl --cacert "$ca" --fail https://localhost/client/user/landingPage
rm -f "$ca"
```

Only after resolving the launch blockers, point the domain's DNS A record at the VPS, set `APP_DOMAIN` to the bare domain and `APP_BIND_IP=0.0.0.0`, and run `sudo docker compose up -d --wait`. Keep public TCP 80 and 443 reachable for Caddy's automatic HTTPS and HTTP redirects. Do not publish an AAAA record unless IPv6 is also configured and verified. Test public HTTPS, owner admin login, and upload/read policy with the real Supabase project before accepting live data.

### Operations

```sh
sudo docker compose logs --tail=100 -f app mysql caddy
sudo docker stats --no-stream $(sudo docker compose ps -q)
df -h
sudo docker compose stop               # Retain containers and data
sudo docker compose up -d --wait        # Start again
```

`docker compose down` removes containers and the network but keeps the named volumes. **Never run `docker compose down -v`, remove production volumes, or prune volumes on the production host.** This can erase MySQL data and Caddy's certificate state.

**Update the app:** record the current image digests; set `APP_IMAGE` and `MIGRATION_IMAGE` to the new matching pair and pull both as above. For a schema change, back up first, stop the app with `sudo docker compose stop app`, and explicitly run the new migrator as above before restarting. If migration fails, stop and investigate; do not proceed with the new app. Run `sudo docker compose up -d --wait app`, then check Compose status, logs and the proxied page as in step 3. After editing `Caddyfile`, recreate Caddy with `sudo docker compose up -d --wait --force-recreate caddy`.

**Roll back the app:** set `APP_IMAGE` to the previous recorded app digest, pull it with `sudo docker compose pull app` if needed, and re-run `sudo docker compose up -d --wait app` and the same checks. Do this only if the old app supports the current schema. Changing images does not undo migrations; recover an incompatible schema from a verified backup using the restore procedure, not by running the old migrator.

**Back up:** run a logical dump of the app database (including Prisma migration history). Avoid concurrent DDL while dumping. Keep dumps outside the checkout, check command success before treating the output as a backup, and copy it to protected off-server storage. Supabase objects need a separate backup plan.

```sh
(
  set -eu
  umask 077
  dir="$HOME/persis-backups"
  mkdir -p "$dir"
  chmod 700 "$dir"
  backup="$dir/persis-$(date -u +%Y%m%dT%H%M%SZ).sql"
  tmp=$(mktemp "$backup.tmp.XXXXXX")
  trap 'rm -f "$tmp"' EXIT
  trap 'exit 1' HUP INT TERM
  sudo docker compose exec -T mysql sh -ec '
    MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot --single-transaction \
      --quick --no-tablespaces --set-gtid-purged=OFF "$MYSQL_DATABASE"
  ' > "$tmp"
  mv "$tmp" "$backup"
  printf 'Backup written to %s\n' "$backup"
)
```

The single quotes expand MySQL variables inside the container, not in the host shell. The unprivileged shell writes and renames the dump, so it remains owned by the deploy user, not root. Do not run the whole block under `sudo`.

**Restore:** rehearse in a separate Compose project with a fresh volume. Start **only MySQL** with the intended accounts and an empty database; import before starting the app or running migrations. For recovery, keep the app stopped and preserve the old database/volume before switching. Do not import over live data. Verify migration status and data, then start a compatible app release.

```sh
backup=/path/to/persis-backup.sql
sudo docker compose exec -T mysql sh -ec '
  MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot "$MYSQL_DATABASE"
' < "$backup"
```
