## Panneau de réglages

L'application n'a pas de comptes utilisateurs. La page de recherche est publique et le panneau de réglages (chemin par défaut `settings`, ou `admin` en mode instance publique) est protégé par le mot de passe de réglages. Il est choisi à l'installation, ou généré aléatoirement s'il est laissé vide (le lire avec `sudo yunohost app setting degoog settings_password`). Sans mot de passe de réglages, toute personne atteignant le panneau pourrait installer des extensions, qui exécutent du code sur le serveur.

## Changer le mot de passe de réglages

```bash
sudo yunohost app setting degoog settings_password -v 'nouveau_mot_de_passe'
sudo yunohost app upgrade degoog
```

## Changer le mode instance publique

```bash
sudo yunohost app setting degoog public_instance -v yes
sudo yunohost app upgrade degoog
```

`DEGOOG_BASE_URL` reste synchronisé avec l'URL de l'application : après `yunohost app change-url`, rien n'est à faire manuellement.
