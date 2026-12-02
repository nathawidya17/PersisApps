# PersisApps

## Development

Run `npm ci` and `npm run dev`, then open <http://localhost:3000>. Configure a development database and Supabase project before using database or upload features.

## Single-server deployment

Run the commands from the deployment checkout with Docker Engine and Compose v2. Keep the Compose project name (`persis`) stable: it prefixes the network and the MySQL and Caddy volumes. Use a current Docker Engine (28 or newer) for loopback-only publishing.

**Keep this stack private for now.** The current middleware checks admin pages, not `/server/api/admin/*`, and some admin handlers read or change data without checking authentication. Fix and verify API authorization before opening the public listener or loading real data. Also verify Supabase Storage access to student documents and payment proofs; the upload handlers generate public URLs.

### 1. Configure the environment and image

```sh
(umask 077; cp -n .env.example .env)
chmod 600 .env
docker compose config --quiet
```

- **Compose:** Set `APP_IMAGE` to a local image tag or a release image tag/digest for `linux/amd64`. Leave `APP_BIND_IP=127.0.0.1` and `APP_DOMAIN=http://localhost` during private verification. Only Caddy publishes host ports; it reaches `app:3000`, and Prisma reaches `mysql:3306`.
- **MySQL:** Set `MYSQL_DATABASE`, `MYSQL_USER`, `MYSQL_PASSWORD`, and `MYSQL_ROOT_PASSWORD`. Use distinct, strong passwords (e.g. `openssl rand -hex 32` for each). The image creates the database and a non-root user with grants on that database only. Initialization values apply to an empty volume; editing `.env` does **not** rotate existing accounts. Root credentials are not passed to the app or migrator.
- **App runtime:** Set `DATABASE_URL` to match the MySQL user and database, with host `mysql`. URL-encode special characters in URL components, not in `MYSQL_PASSWORD`. Keep `?connection_limit=2` as a starting point: the app has several Prisma clients, each with its own pool. Generate a separate `JWT_SECRET` (e.g. `openssl rand -hex 32`); never use the app's fallback in production. `SUPABASE_SERVICE_ROLE_KEY` is optional and server-only. If omitted, uploads use the baked anon key and need compatible policies on `ppdb_uploads`.
- **Next.js build time:** `NEXT_PUBLIC_SUPABASE_URL` and `NEXT_PUBLIC_SUPABASE_ANON_KEY` are required **public** build arguments, not Compose runtime settings. Optional overrides: `NEXT_PUBLIC_BANK_NAME`, `NEXT_PUBLIC_ACCOUNT_NUMBER`, `NEXT_PUBLIC_ACCOUNT_HOLDER`, and `NEXT_PUBLIC_REGISTRATION_FEE`. Confirm payment details with the owner; changing these values requires rebuilding the image. Never pass the service-role key or other secrets as build arguments.

For a disposable local build, use dummy public values and set `APP_IMAGE=persis-app:local`. Run the build off the VPS (it installs dependencies and fetches fonts). On a local ARM machine, omit `--platform linux/amd64` for a native-only test image:

```sh
docker build --platform linux/amd64 -t persis-app:local \
  --build-arg NEXT_PUBLIC_SUPABASE_URL=https://example.invalid \
  --build-arg NEXT_PUBLIC_SUPABASE_ANON_KEY=local-smoke-anon-key .
```

### 2. Initialize the database and start privately

```sh
docker compose up -d --wait mysql
docker build --target migrate -t persis-migrate:release .
DATABASE_URL="$(grep -m1 '^DATABASE_URL=' .env | cut -d= -f2-)" \
  docker run --rm --network persis_default -e DATABASE_URL persis-migrate:release
docker compose up -d --wait
```

The one-off image runs `prisma migrate deploy` using the lockfile-pinned CLI and the migrations in `prisma/migrations/`. Build it from the **same source revision as the app release** (prefer building off-server and transferring the image). The command passes only the URL, which must be on one unquoted `DATABASE_URL=...` line in `.env`. For a custom project name, use it consistently in all Compose commands and replace `persis_default` with `<project>_default`. The standalone app does not migrate or seed on startup. Re-running `migrate deploy` applies pending migrations only; the initial migration targets a fresh database, not an existing unmanaged schema.

The migration creates no accounts or master data. The owner must provision the first `tb_users` row through a trusted administrative process: name, unique email, phone, `role=admin`, and a bcrypt hash of an owner-controlled password (never store plaintext). The owner must also configure active `tb_jenis_pembayaran` records with the approved names and amounts for re-enrollment and billing, and confirm the displayed registration fee and bank details.

**MySQL sizing:** Keep the InnoDB buffer pool at 128 MiB (the usual MySQL default, pinned here so it stays small). Cap connections at 40 instead of the default 151 to limit concurrent per-session allocations on a shared 2 GB host. Expire binary logs after seven days instead of 30 to reduce disk growth on the 30 GB disk; this is time-based retention, not a disk quota or a backup. Check memory, swap, disk and connection usage under real load before tuning.

### 3. Verify privately, then plan cutover

```sh
docker compose run --rm --no-deps caddy \
  caddy validate --config /etc/caddy/Caddyfile --adapter caddyfile
docker compose ps
curl --fail http://localhost/client/user/landingPage
```

Use dummy credentials and a separate project name for a disposable test. For verification on a remote host, keep the loopback bind and forward port 80 with `ssh -N -L 8080:127.0.0.1:80 user@host`, then browse to <http://localhost:8080>. The HTTP check does not verify production secure-cookie behavior. For a private TLS smoke test on the Docker host, keep the loopback bind and trust Caddy's local CA only for the test request:

```sh
APP_BIND_IP=127.0.0.1 APP_DOMAIN=localhost \
  docker compose up -d --wait --no-deps --force-recreate caddy
ca=$(mktemp)
docker compose cp caddy:/data/caddy/pki/authorities/local/root.crt "$ca"
curl --cacert "$ca" --fail https://localhost/client/user/landingPage
rm -f "$ca"
```

Only after resolving the launch blockers, point the domain's DNS A record at the VPS, set `APP_DOMAIN` to the bare domain and `APP_BIND_IP=0.0.0.0`, and run `docker compose up -d --wait`. Keep public TCP 80 and 443 reachable for Caddy's automatic HTTPS and HTTP redirects. Do not publish an AAAA record unless IPv6 is also configured and verified. Test public HTTPS, owner admin login, and upload/read policy with the real Supabase project before accepting live data.

### Operations

```sh
docker compose logs --tail=100 -f app mysql caddy
docker stats --no-stream $(docker compose ps -q)
df -h
docker compose stop               # Retain containers and data
docker compose up -d --wait        # Start again
```

`docker compose down` removes containers and the network but keeps the named volumes. **Never run `docker compose down -v`, remove production volumes, or prune volumes on the production host.** This can erase MySQL data and Caddy's certificate state.

**Update the app:** set `APP_IMAGE` to the new immutable release tag or digest, then run `docker compose pull app` (skip for a locally built image). If the release has schema changes, back up first, stop the app to avoid writes and old-schema traffic, and run the new release's migrator as above. Then run `docker compose up -d --wait app` and check logs and the proxied page. Rolling back the image is safe only if it is compatible with the current schema. After editing `Caddyfile`, recreate Caddy with `docker compose up -d --wait --force-recreate caddy`.

**Back up:** run a logical dump of the app database (including Prisma migration history). Avoid concurrent DDL while dumping. Keep dumps outside the checkout, check command success before treating the output as a backup, and copy it to protected off-server storage. Supabase objects need a separate backup plan.

```sh
umask 077
mkdir -p "$HOME/persis-backups"
backup="$HOME/persis-backups/persis-$(date -u +%Y%m%dT%H%M%SZ).sql"
docker compose exec -T mysql sh -ec '
  MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysqldump -uroot --single-transaction \
    --quick --no-tablespaces --set-gtid-purged=OFF "$MYSQL_DATABASE"
' > "$backup"
```

**Restore:** rehearse in a separate Compose project with a fresh volume. Start **only MySQL** with the intended accounts and an empty database; import before starting the app or running migrations. For recovery, keep the app stopped and preserve the old database/volume before switching. Do not import over live data. Verify migration status and data, then start a compatible app release.

```sh
backup=/path/to/persis-backup.sql
docker compose exec -T mysql sh -ec '
  MYSQL_PWD="$MYSQL_ROOT_PASSWORD" mysql -uroot "$MYSQL_DATABASE"
' < "$backup"
```
