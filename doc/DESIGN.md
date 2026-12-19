# Design notes (maintainer map)

## Runtime shape
- Upstream ships a prebuilt tarball per release (`degoog_<ver>_prebuild.tar.gz`)
  containing `src/` + `node_modules`; no build step. Frontend styles are
  compiled at boot by the bundled `sass` dependency.
- Server = `bun run src/server/index.ts` with `WorkingDirectory=$install_dir`
  (paths resolve relative to cwd). Bun binary lives in `$install_dir/bin/bun`.
- All on-disk state goes to `$data_dir` via `DEGOOG_DATA_DIR` (absolute), so
  `full_replace` upgrades of `$install_dir` are safe.

## Why bun is a manual pin
`[resources.sources.bun]` is a per-arch asset pin (amd64 uses the baseline
build for old-CPU compatibility). apps_tools autoupdate cannot track a foreign
repository, so bumping bun is manual and tied to upstream's `package.json`
`engines.bun` value.

## Why no SSO/LDAP
Upstream has no user accounts or auth backend; the search page is public and
the settings panel is protected by `DEGOOG_SETTINGS_PASSWORDS`. Gating with
SSOwat would break the app's own password gate (no login flow to federate).

## Why the package requires a settings password
An unlocked instance lets any visitor install extensions, which execute code
as the app user on the server. The install question is therefore mandatory.

## Trailing-slash handling
Degoog redirects `/path/` to `/path` (no-slash canonical). The nginx template
must NOT force a trailing slash: the usual `#sub_path_only rewrite` produces a
redirect loop with the app. The template proxies `location = __PATH__` and
`location __PATH__/` instead.

## Startup readiness
`ynh_systemctl --wait_until="Running on"` against the file log; `NO_COLOR=1`
is set because the banner embeds ANSI codes between words, which breaks
tighter patterns. Log dir comes from `ynh_config_add_logrotate`.

## Upgrade/keep rules
`ynh_setup_source --full_replace --keep=".env bin"` — `.env` is managed
checksummed config, `bin/` holds the bun runtime outside the upstream tree.
