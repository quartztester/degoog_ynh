## Settings panel

The app has no user accounts. The search page is public, and the settings panel (default path `settings`, or `admin` in public-instance mode) is protected by the settings password. It is chosen at install time, or generated randomly when left empty (read it with `sudo yunohost app setting degoog settings_password`). Without a settings password, anyone reaching the panel could install extensions, which run code on the server.

## Changing the settings password

```bash
sudo yunohost app setting degoog settings_password -v 'newpassword'
sudo yunohost app upgrade degoog
```

## Changing the public-instance mode

```bash
sudo yunohost app setting degoog public_instance -v yes
sudo yunohost app upgrade degoog
```

`DEGOOG_BASE_URL` stays in sync with the app URL: after `yunohost app change-url`, nothing needs to be done manually.
