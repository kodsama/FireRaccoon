# Deployment

FireRaccoon ships as a Flutter **web** build served by its own Dart backend in
Docker, which also proxies the Firefly API through `/api/firefly`. Tagged
releases build Android, iOS, macOS, Windows, and Linux installers via
`.github/workflows/release.yml`.

## GitHub Releases (`0.1`, `1.0.0`, …)

Releases ship only from `main`. Integration work lands on `dev` and reaches
`main` through a pull request — never by pushing a version tag from `dev`
alone.

1. Land changes on `dev`.
2. Open a PR `dev` → `main` and merge it.
3. On `main`, bump `version:` in root `pubspec.yaml` (for example `0.1.1+1`)
   if that bump was not already in the PR. The part before `+` is the release
   name; the part after is the build number shown in Settings.
4. Tag and push from `main` only, using the bare version name (never a `v`
   prefix):

```bash
git checkout main
git pull
# After pubspec version: 0.1.1+1
git tag 0.1.1
git push origin 0.1.1
```

The release workflow fails early if:

- the tagged commit is not on `main`, or
- the tag does not match the pubspec version name

Do not tag `0.1.1+1`; GitHub / GHCR use the name only (`0.1.1`).

GitHub immutable releases permanently reserve a tag name once a release for it
has been published. Deleting that release does not free the name; bump the
version instead. Do not invent a `v`-prefixed twin of a burned tag.

For the same reason a release that lacks a file is not published. Nothing can be
added to it afterwards, so it stays a draft, visible to the owner only. The run
fails and names what is missing (`tool/release_files.sh` holds the list), and
`release-retry.yml` runs the failed jobs again, twice at most. After that, run
them again from the Actions page, or publish the draft by hand as it is.

Pushing a version tag that points at `main` builds every platform in parallel
and attaches artifacts to a GitHub Release for that tag:

| Platform | Artifacts |
|----------|-----------|
| Android | `*.apk`, `*.aab` |
| iOS | unsigned `*.ipa` |
| macOS | `FireRaccoon-macos.dmg`, macOS MCP binary |
| Windows | Inno `*.exe` installer, WiX `*.msi`, raw Release `.zip`, Windows MCP binary |
| Linux | `*.AppImage`, `*.deb`, `*.rpm`, bundle `.tar.gz`, Linux MCP binary |
| Web | `FireRaccoon-web.tar.gz` |
| Docker | `ghcr.io/<owner>/fireraccoon:<tag>` (and `:latest`), `linux/amd64` + `linux/arm64` |

Every `flutter build` uses `--obfuscate --split-debug-info=build/symbols/<platform>`.
Keep the uploaded `*-symbols` artifacts to de-obfuscate crash traces.

All GUI installers are **unsigned**. Store / notarized distribution needs secrets
(Android keystore, Apple certs, Windows code-signing). Without them: Gatekeeper
blocks the macOS DMG on other machines, unsigned IPAs cannot install on devices,
Windows SmartScreen warns, and Android packages stay debug-key signed.

On Linux the Firefly credentials go to the Secret Service through libsecret, so
a host without it, or without a running keyring, has nowhere to keep them. The
`.deb` and `.rpm` both declare the dependency. An AppImage declares none by
design and relies on the host, which is fine on a normal desktop and is the one
format that can be installed somewhere secure storage will not work; the app
reports that as an unreadable store rather than as an empty one.

Packaging configs: `distribute_options.yaml`, `windows/packaging/exe/`,
`linux/packaging/{appimage,deb}/`, `packaging/windows/product.wxs`,
`packaging/linux/` (desktop entry, `.rpm`).

## Docker (web only)

The Dockerfile is a multi-stage build: Flutter compiles arch-independent
`build/web` on the host (`BUILDPLATFORM`), then `fireraccoon_server` is AOT-compiled
on the image's target arch (`TARGETPLATFORM`, via QEMU when cross-building
arm64). The runtime image runs that binary on port 8080 with `DATA_DIR=/data`.
Release CI pushes a multi-arch manifest (`linux/amd64`, `linux/arm64`). Nothing
from the host `./build/web` directory is mounted at runtime; app state belongs
on the `fireraccoon_data` volume.

Tagged releases publish that image to GHCR (anonymous pull; package is public):

```bash
docker pull ghcr.io/kodsama/fireraccoon:latest
docker run -p 8082:8080 ghcr.io/kodsama/fireraccoon:latest
```

Pin a version with the release tag, e.g. `ghcr.io/kodsama/fireraccoon:0.1`.
Inspect platforms with `docker buildx imagetools inspect ghcr.io/kodsama/fireraccoon:latest`.

### Build and run one container

```bash
docker build -t fireraccoon .
docker run -p 8082:8080 fireraccoon
```

Open http://localhost:8082.

### Docker Compose

Two ready-made files under [`examples/`](examples/). Run them from the **repo
root**. Both publish on loopback only; put a reverse proxy in front for TLS.

#### App only

When Firefly already runs somewhere else:

```bash
docker compose -f docs/examples/compose.fireraccoon-only.yml up -d
# FireRaccoon → http://127.0.0.1:8082
```

```yaml
services:
  fireraccoon:
    image: ghcr.io/kodsama/fireraccoon:latest
    ports:
      - "127.0.0.1:8082:8080"
    restart: unless-stopped
```

Open FireRaccoon, set Server URL to your existing Firefly HTTPS (or HTTP)
endpoint, paste a token. Full file:
[`examples/compose.fireraccoon-only.yml`](examples/compose.fireraccoon-only.yml).

#### App + Firefly III + MariaDB

```bash
# Edit CHANGE_ME_* in the file first (APP_KEY must be 32 characters).
docker compose -f docs/examples/compose.fireraccoon-firefly.yml up -d
# FireRaccoon → http://127.0.0.1:8082
# Firefly III → http://127.0.0.1:8081
```

```yaml
services:
  fireraccoon:
    image: ghcr.io/kodsama/fireraccoon:latest
    ports:
      - "127.0.0.1:8082:8080"
    restart: unless-stopped

  firefly-app:
    image: fireflyiii/core:latest
    ports:
      - "127.0.0.1:8081:8080"
    depends_on: [firefly-db]
    environment:
      APP_KEY: "CHANGE_ME_32_CHARS_OF_RANDOM_KEY"
      DB_CONNECTION: mysql
      DB_HOST: firefly-db
      DB_DATABASE: firefly
      DB_USERNAME: firefly
      DB_PASSWORD: "CHANGE_ME_DB_PASSWORD"
      TRUSTED_PROXIES: "**"
    volumes:
      - firefly_upload:/var/www/html/storage/upload

  firefly-db:
    image: mariadb:10.11
    environment:
      MYSQL_USER: firefly
      MYSQL_PASSWORD: "CHANGE_ME_DB_PASSWORD"
      MYSQL_DATABASE: firefly
      MYSQL_RANDOM_ROOT_PASSWORD: "yes"
    volumes:
      - firefly_db:/var/lib/mysql

volumes:
  firefly_upload:
  firefly_db:
```

Full file:
[`examples/compose.fireraccoon-firefly.yml`](examples/compose.fireraccoon-firefly.yml).

1. Open Firefly, finish the installer, create a personal access token.
2. Open FireRaccoon → Settings → URL `http://127.0.0.1:8081` (or your public
   HTTPS URL behind a proxy) → paste the token. Enable “allow insecure HTTP”
   for local `http://`.

Volumes `firefly_upload` and `firefly_db` persist Firefly data.

#### Local demo from repo root

Root [`compose.yml`](../compose.yml) builds FireRaccoon from source and starts
the same three services with **demo** passwords (localhost only):

```bash
docker compose up --build
```

| Service | Published port | URL |
|---------|----------------|-----|
| FireRaccoon (`fireraccoon`) | `127.0.0.1:8082` → 8080 | http://127.0.0.1:8082 |
| Firefly III (`firefly-app`) | `127.0.0.1:8081` → 8080 | http://localhost:8081 |
| MariaDB (`firefly-db`) | none | internal only |

After editing app source, rebuild and recreate the web service:

```bash
docker compose up -d --build --force-recreate fireraccoon
```

### Deploy on a server with Docker Compose

Use the example files above (or root `compose.yml`) when the host should serve
FireRaccoon beyond a laptop. Do not leave demo passwords or open Firefly ports
on the public internet.

**1. Prepare the host**

- Docker Engine and Compose v2
- A reverse proxy that terminates TLS (Caddy, nginx, Traefik, or a cloud LB)
- DNS for the hostname you will use (e.g. `finance.example.com`)

**2. Choose a layout**

| Goal | Command |
|------|---------|
| App only (Firefly elsewhere) | `docker compose -f docs/examples/compose.fireraccoon-only.yml up -d` |
| App + Firefly + DB | Edit secrets, then `docker compose -f docs/examples/compose.fireraccoon-firefly.yml up -d` |
| Build UI from this git checkout | Uncomment `build.context` in the example, or use root `compose.yml` |

**3. Harden before first `up`**

| Change | Why |
|--------|-----|
| New random `APP_KEY` (32 chars) | Firefly encryption key; keep a backup |
| New matching DB passwords | Placeholders / demo passwords are not secrets |
| Ports | Keep `127.0.0.1:…` and terminate TLS on the host, or attach services only to the proxy Docker network |

Then proxy the whole of `https://finance.example.com` to `127.0.0.1:8082` (see
the nginx example below). Do not send `/api` anywhere else: the image serves its
own API there and passes Firefly calls on itself, so Firefly needs no public
address of its own unless you use its web pages.

**4. First boot**

1. Open Firefly, finish the installer, create a personal access token.
2. Open FireRaccoon and follow the setup: storage password, admin account, the
   address the FireRaccoon container reaches Firefly on, and the token.
3. Confirm volumes exist: `docker volume ls | grep fire`.

**5. Updates**

```bash
# GHCR image (examples/)
docker compose -f docs/examples/compose.fireraccoon-only.yml pull
docker compose -f docs/examples/compose.fireraccoon-only.yml up -d

# Built from this repo
git pull
docker compose up -d --build --force-recreate fireraccoon
```

Firefly / MariaDB keep data in named volumes across image updates. Still run
backups before major upgrades.

### Cosmos Cloud

App only, app next to Firefly, or full Firefly stack on
[Cosmos Cloud](https://cosmos-cloud.io/): see [Cosmos Cloud](cosmos-cloud.md)
and the JSON files under [`examples/`](examples/).

### What backs up what

Three separate things, and only the first can rebuild a working instance:

| | Covers | Leaves out | Taken from |
|---|---|---|---|
| `tool/firefly_backup.sh` | Firefly database, uploaded attachments, `compose.yml` | nothing needed to restore, given `APP_KEY` | the server shell |
| **Firefly backups** (Settings) | accounts, transactions with every split, budgets, categories, tags, bills, piggy banks, recurring rules, currencies and the files attached to them, plus Firefly's own CSV export of rules and budget limits | database, `APP_KEY`, webhooks | the app, or `create_backup` over MCP |
| **Export settings** (Settings) | people, roles, account assignments and classifications, layout, preferences, the Firefly URL | agent keys, your Firefly data, profile photos, biometrics | the app |

A Firefly backup protects against a change someone made, not against a
destroyed instance: an API client cannot reach the database or the instance key,
so the volume archive is still the one that rebuilds a server.

### Firefly backups

Settings → Firefly backups takes one, lists what is held, and restores from any
of them. The same backups are reachable over MCP, so an agent can take one
before a bulk change and put it back afterwards.

Each backup is named for the moment it was taken with the offset kept
(`20260901T222736+0200`), so a stamp still reads a year later from a machine in
another zone. Two taken inside the same second get a suffix rather than one
overwriting the other. Inside are three things:

| File | What it is |
|---|---|
| `manifest.json` | when, by which Firefly user, how many of each entity, what failed, and a digest per file |
| `snapshot.json` | the versioned JSON a restore reads back |
| `csv/*.csv` | Firefly's own export of all nine data sets, the archival half |

Where they live depends on the deployment. Local mode writes them beside the
app's own data; server mode seals them in `DATA_DIR` alongside the rest of its
state, so every client of one server sees the same list. A standalone web build
in local mode keeps them in the browser's IndexedDB and asks the browser not to
evict them. Clearing the site's data still deletes them, so download the ones
that matter.

**A password** on a backup seals everything carrying ledger data: the snapshot
and every CSV, AES-256-GCM under a PBKDF2 key derived from the password and a
salt the manifest keeps. The manifest itself stays readable, so a list of
backups is still a list; it holds counts and a moment rather than rows.
Restoring, verifying or reading a file out of a sealed backup asks for the
password, and nothing stores it. A backup nobody can produce the password for is
a backup nobody can restore.

**Verifying** checks a backup two ways and writes nothing: whether it is still
what its manifest describes (every part present, sizes and digests unchanged, a
sealed one opening with the password given), and then how far the ledger has
moved since it was taken, counted by row.

**Restoring** compares the backup against a fresh reading of the ledger and
plans row by row: what the ledger lost is recreated, what differs is written
back, and what was added since is left alone unless deletes are asked for. The
plan is shown before anything is written, a fresh backup is taken first, and a
backup belonging to a different Firefly user is refused.

A restored row is a new row. Firefly assigns identifiers and an API client
cannot ask for one, so anything naming the old identifier is pointed at the new
one and the mapping is reported. Attached files are put back on the rows they
came from. Rules, budget limits and currencies ride along but cannot be written
back through the API.

### Backup and restore (Docker)

Firefly III has no built-in backup. For this Compose stack, use
[`tool/firefly_backup.sh`](../tool/firefly_backup.sh), which follows the
[Firefly Docker backup guide](https://docs.firefly-iii.org/how-to/firefly-iii/advanced/backup/):
it archives the `firefly_db` and `firefly_upload` volumes plus a copy of
`compose.yml`.

Firefly III is paused for the seconds the copy takes, since a database copied
while it writes may not open again. A restore checks the archive first and
changes nothing when it is damaged.

```bash
# Show volume names this project will use
bash tool/firefly_backup.sh volumes

# Write backups/firefly-backup-YYYY-MM-DD.tar.gz
bash tool/firefly_backup.sh backup

# Restore (stop the stack first)
docker compose down
bash tool/firefly_backup.sh restore backups/firefly-backup-2026-07-29.tar.gz
docker compose up -d
```

Store `APP_KEY` and database passwords with the archive. Volumes alone cannot
rebuild a working Firefly instance. After any restore, run a trial restore on
a throwaway machine before you need it.

Cron example (daily at 01:01):

```cron
1 1 * * * cd /path/to/FireRaccoon && bash tool/firefly_backup.sh backup /var/backups/firefly
```

### Demo credentials (local only)

The bundled `compose.yml` uses **fixed, non-production** values so you can
spin up a stack quickly:

| Setting | Default | Notes |
|---------|---------|-------|
| `APP_KEY` | 32-char placeholder | Change before any shared/network use |
| `DB_PASSWORD` / `MYSQL_PASSWORD` | `secret_firefly_password` | Demo only |

These passwords are intentional for local development and are **not secrets**.
Never expose this Compose stack to the internet without replacing every default
credential and enabling TLS.

### Credentials

#### Local mode (`FIRERACCOON_MODE=local`)

Credentials are never embedded in builds or images. Users connect once via
**Settings → Firefly III connection**; values stay in platform secure storage.

#### Server mode (Docker, `FIRERACCOON_MODE=server`)

- Set `DATA_PASSWORD` in Compose / secrets. On every boot the server uses
  it to **create** (empty `DATA_DIR`) or **unlock** the encrypted store.
  End users then only enter their **account** password at `/login`.
- If the store already exists and `DATA_PASSWORD` is missing, the UI
  tells the operator to set the env var (optional emergency unlock only).
- The server will not create a store with the `CHANGE_ME` password of the
  examples.
- If `DATA_DIR` is empty and the env var is unset, a one-time create form
  appears. It asks for the setup code the server prints in its log
  (`docker logs fireraccoon`), so that only you can claim a new server. After
  that, put the same password in `DATA_PASSWORD` so
  restarts unlock automatically.
- Mount durable state on volume `fireraccoon_data` (default) or a bind path:
  `./data/fireraccoon:/data`.
- Do not put the storage password inside `DATA_DIR`. Back up the volume and
  keep `DATA_PASSWORD` safe separately.
- Behind a reverse proxy, set `TRUSTED_PROXIES` to the address the server sees
  the proxy on, or an IPv4 range (`172.16.0.0/12` covers the default Docker
  networks), and have the proxy send `X-Forwarded-For`. Five wrong passwords
  lock a name for that caller only. Without this every caller looks like the
  proxy, so anyone can lock a member out by guessing. Leave it unset when the
  port is reachable without the proxy.
- After unlock, first visit runs admin setup (URL + token + admin user) unless
  you bootstrap `FIREFLY_URL` / `FIREFLY_TOKEN`.

## Manual web build

```bash
flutter pub get
flutter build web --release --csp --no-web-resources-cdn
```

The two flags keep the renderer on your own server instead of Google's. Flutter
still asks `fonts.gstatic.com` for characters the bundled fonts lack.

Serve `build/web/` with any static file server (nginx, Caddy, `dart pub global run dhttpd`, etc.).

## Production checklist

- [ ] Use HTTPS for both FireRaccoon and Firefly III
- [ ] Put a reverse proxy in front (nginx, Traefik, Caddy)
- [ ] Set `TRUSTED_PROXIES` and pass `X-Forwarded-For` so nobody can lock others out
- [ ] Pass `X-Forwarded-Proto` so the session cookie is marked `Secure`
- [ ] For a static build without the server, proxy `/api` to Firefly on the same origin (see [Firefly connection](firefly-connection.md))
- [ ] Change `APP_KEY` and database passwords in `compose.yml`
- [ ] Bind Compose ports to `127.0.0.1` (or omit host publishes) so only the proxy is public
- [ ] Do not bake production tokens into images
- [ ] Deploy via image rebuild or GHCR pull; do not bind-mount host `build/web`

## Example nginx reverse proxy

Host nginx in front of Compose services published on loopback:

```nginx
server {
    listen 443 ssl;
    server_name finance.example.com;

    # The web app, its own API and the Firefly proxy (Compose → 127.0.0.1:8082)
    location / {
        proxy_pass http://127.0.0.1:8082;
        proxy_set_header Host $host;
        # Marks the session cookie Secure.
        proxy_set_header X-Forwarded-Proto $scheme;
        # Who is calling, for the sign-in limit (see TRUSTED_PROXIES).
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_http_version 1.1;
        proxy_set_header Connection "";
        # A Firefly backup is uploaded whole; nginx stops at 1 MB by default.
        client_max_body_size 256m;
    }
}
```

If nginx runs in Docker on the same Compose network, replace the upstream with
the service name (`http://fireraccoon:8080`) and do not publish the container
port on the host.

A static web build with no FireRaccoon server behind it (`flutter build web`) is
the one that needs Firefly on the same origin: there, also proxy `/api/` to
Firefly III. See [Firefly connection](firefly-connection.md).

## Desktop and mobile

CI builds **unsigned** release artifacts for macOS, Windows, Linux, Android APK,
and iOS. Android release builds in this repo still use the debug keystore so
`flutter build apk --release` works out of the box — store distribution requires
your own signing config (see `.github/workflows/release.yml` comments).

Distribution is platform-specific:

| Platform | Command |
|----------|---------|
| macOS | `flutter build macos --release` |
| Windows | `flutter build windows --release` |
| Linux | `flutter build linux --release` |
| Android | `flutter build apk --release` |
| iOS | `flutter build ios --release` (requires Xcode signing for devices) |

Code signing, notarization, and store submission are outside this guide.

The macOS build is deliberately unsandboxed. `flutter_secure_storage` keeps the
Firefly credentials in the login Keychain, and a sandboxed app is confined to its
own keychain access group unless it carries `keychain-access-groups`, which only
signs with a development certificate. Releases here are unsigned, so a sandboxed
build finds an empty store on every launch and asks the person to connect a
server again. Because an ad-hoc signature changes with every build, macOS asks
once per build before letting the app read the item back.

## CI builds

GitHub Actions (`.github/workflows/ci.yml`) runs on every push and pull request:

1. Format check, `flutter analyze`, and `flutter test`
2. Parallel release builds for all supported platforms

Set `FLUTTER_VERSION` in the workflow to match your local SDK when upgrading.
