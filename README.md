# Ryū Ink

Habillage à l'encre pour GNOME, installé par `g-os-installer`.

| Élément | Contenu |
|---|---|
| `Ryu-Katana/` | Thème de curseurs |
| `Plymouth/` | Écran de démarrage et son installateur |
| `Ryu-Ink.tar.zst.sha256` | Empreinte de l'archive d'icônes |

Les icônes (`Ryu-Ink.tar.zst`) sont jointes à la dernière version publiée du dépôt. L'empreinte doit toujours correspondre à cette archive.

## Publier de nouvelles icônes

```sh
tar --exclude=icon-theme.cache -cf - Ryu-Ink | zstd -T0 -o dist/Ryu-Ink.tar.zst
(cd dist && sha256sum Ryu-Ink.tar.zst) > Ryu-Ink.tar.zst.sha256
git commit -am "feat: nouvelles icônes" && git push
gh release create v2 dist/Ryu-Ink.tar.zst
```

## Licences

Les actions et les icônes symboliques viennent de WhiteSur, sous licence GPL-3.0 (`COPYING.WhiteSur` dans l'archive). Les images du champ de mot de passe viennent de Plymouth (`Plymouth/COPYING-Plymouth`).
