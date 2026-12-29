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

[0BSD](LICENSE) pour les créations de Ryū Ink : icônes dessinées, curseurs, écran de démarrage et scripts. Utilisation, modification et redistribution libres, sans condition.

Deux exceptions gardent leur licence d'origine :

| Éléments | Origine | Licence |
|---|---|---|
| Dans l'archive : actions, icônes symboliques et autres icônes reprises de WhiteSur | [WhiteSur](https://github.com/vinceliuice/WhiteSur-icon-theme), de vinceliuice et contributeurs | [GPL-3.0](LICENSE.GPL-3.0) |
| Dans `Plymouth/ryu-ink/` : `bullet.png`, `capslock.png`, `entry.png`, `keyboard.png`, `keymap-render.png` et `lock.png` | Thème Spinner de Plymouth | [GPL-2.0](Plymouth/COPYING-Plymouth) |

Les illustrations de Ryū Ink ont été générées avec OpenAI.
