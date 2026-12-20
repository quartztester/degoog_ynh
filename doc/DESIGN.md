# degoog — packaging design

Search aggregator with no user accounts; the single settings password that gates extension installs shapes the package.

Anything not mentioned below is standard YunoHost boilerplate identical in most packages.

## Lifecycle
- **Install:** questions (password blank→random) → main prebuild tarball + bun into `$install_dir/bin` → `.env` render → nginx+systemd+logrotate → start gated on `Running on` in file log ([scripts/install L15-L20](../scripts/install#L15-L20), [L27-L28](../scripts/install#L27-L28), [L56](../scripts/install#L56)).
- **Upgrade:** same sources; `full_replace` of install_dir keeping `.env bin`; settings `set_default` for old installs ([scripts/upgrade L22-L23](../scripts/upgrade#L22-L23), [L31](../scripts/upgrade#L31)).
- **Backup/restore:** install_dir, data_dir, nginx, unit, logrotate, /var/log archived; nothing regenerated on restore except service start wait.

## Decisions
- **Source:** `main` = upstream release asset `degoog_<ver>_prebuild.tar.gz` (src + node_modules, no build step; sass compiles styles at boot), autoupdate `latest_github_release` + asset regex ([manifest.toml L60-L64](../manifest.toml#L60-L64)); `bun` = foreign-repo manual pin, per-arch, amd64 on the *baseline* build for old-CPU compat; autoupdate cannot track a cross-repo asset, comment documents it ([manifest.toml L67-L73](../manifest.toml#L67-L73)).
- **Runtime:** bun v1.4.4 zip extracted to `$install_dir/bin/bun` ([scripts/_common.sh L7-L9](../scripts/_common.sh#L7-L9)); upstream `engines.bun` ties app↔bun versions — bump together.
- **Services:** single unit; `DEGOOG_DOCKER=1` in .env makes in-app restarts exit-and-let-systemd-restart instead of self-forking ([conf/env L9](../conf/env#L9)).
- **Storage:** SQLite indexer under `$data_dir` via absolute `DEGOOG_DATA_DIR` ([conf/env L4](../conf/env#L4)); Postgres/Valkey are admin-side extras, not provisioned.
- **Auth:** `ldap=false sso=false` — upstream has no user accounts to federate; one permission, public visitors ([manifest.toml L25-L26](../manifest.toml#L25-L26)).
- **Email:** no mail.
- **Path:** subdir fine; see Don't break #1 for the slash contract.
- **Ports/firewall:** loopback only, nothing exposed.
- **Scheduler:** none.
- **Migration:** first release; `set_default` regenerates a *new* random settings password if absent on an old install — never reuse upstream's ephemeral startup password ([scripts/upgrade L22](../scripts/upgrade#L22)).
- **Sandboxing:** template sandbox set as-is, no relaxations; the app shells out to git for extension-store clones, which the syscall filter permits.
- **Backup:** see Lifecycle; `.env` (holds the settings password) travels inside install_dir.
- **Admin-surface:** no config panel — upstream's own settings UI owns engines/themes/transports; admin CLI knobs are settings `settings_password`/`public_instance`, re-rendered by `degoog_add_env` ([scripts/_common.sh L11-L20](../scripts/_common.sh#L11-L20)).

## Don't break
1. **No trailing-slash rewrite in nginx.** Degoog redirects `/path/`→`/path`; the usual `#sub_path_only rewrite` creates a 301 loop (broke 3 CI scenarios). The exact+prefix proxy pair is the fix ([conf/nginx.conf L2-L21](../conf/nginx.conf#L2-L21)).
2. **`NO_COLOR=1` + wait pattern `Running on` only.** The banner embeds ANSI codes between "on" and the URL; tighter patterns never match ([scripts/install L56](../scripts/install#L56), [conf/env L11](../conf/env#L11)).
3. **`--keep=".env bin"` on upgrade full_replace.** Dropping `bin` deletes bun → unit 203/EXEC; dropping `.env` loses the password ([scripts/upgrade L31](../scripts/upgrade#L31)).
4. **conf/env password token is redaction-bait.** Tool round-trips through `PASSWORD=` lines can mangle `__SETTINGS_PASSWORD__` into a truncated literal that renders *silently* (dots escape the token charset); byte-verify before touching ([conf/env L6](../conf/env#L6)).
5. **bun pin lives outside autoupdate.** App autoupdate PRs will bump the app under an old bun if upstream changes `engines`; check it on every bump ([manifest.toml L67](../manifest.toml#L67)).
