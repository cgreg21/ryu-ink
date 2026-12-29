# Ryū Ink pour Plymouth

Le dragon sombre du thème Ryū Ink accompagne le démarrage, l’arrêt et le redémarrage. Un petit yin-yang en lavis tourne au centre, près du bord inférieur de l’écran dans une boucle de 32 images. Le papier ivoire, les volutes de fusain et les quelques veines carmin reprennent la palette de l’illustration de référence. Plymouth conserve son champ de saisie pour le déverrouillage d’un disque chiffré et affiche une barre de progression pendant les mises à jour hors ligne.

Le fond est composé en 1920 × 1200 pour un écran 16:10. Plymouth ajuste le fond aux dimensions du mode vidéo de démarrage. Sur un écran d’un autre format, les proportions du fond peuvent varier.

## Installer et activer sur Fedora

Le module `two-step` est déjà présent sur la Fedora qui a servi au test. S’il manque sur une autre Fedora, installer le paquet `plymouth-plugin-two-step`.

Ouvre un terminal dans le dossier décompressé, à côté du dossier `ryu-ink`. Note le nom du thème qui ressort de la première commande pour pouvoir le rétablir.

```bash
plymouth-set-default-theme
sudo install -d /usr/share/plymouth/themes/ryu-ink
sudo install -m 0644 ryu-ink/*.plymouth ryu-ink/*.png /usr/share/plymouth/themes/ryu-ink/
sudo restorecon -R /usr/share/plymouth/themes/ryu-ink
sudo plymouth-set-default-theme ryu-ink
sudo dracut --force --kver "$(uname -r)"
sudo lsinitrd "/boot/initramfs-$(uname -r).img" | rg 'ryu-ink\.plymouth|ryu-ink/background\.png|two-step\.so'
```

La commande reconstruit l’initramfs du noyau en cours. Les trois fichiers listés permettent de vérifier que le moteur, le thème et le fond sont présents avant le redémarrage sur ce noyau.

## Installer sur CachyOS

`sudo bash installer.sh` détecte `mkinitcpio`, ajoute le module `plymouth` à `HOOKS` s’il manque, vérifie une image d’essai, puis refait les images de démarrage (avec `limine-mkinitcpio` si Limine est utilisé). Pour revenir en arrière, choisir un autre thème avec `sudo plymouth-set-default-theme`, puis lancer `sudo limine-mkinitcpio` ou `sudo mkinitcpio -P`.

## Rétablir le thème précédent

Le thème d’origine de la session est `bgrt`. Si ton thème précédent portait un autre nom, substitue-le à `bgrt`.

```bash
sudo plymouth-set-default-theme bgrt
sudo dracut --force --kver "$(uname -r)"
```

## Crédits

Fond issu de la collection Ryū Ink. Yin-yang dessiné pour ce thème. Les six images du champ de mot de passe proviennent du thème Spinner de Plymouth. Leur licence est fournie dans `COPYING-Plymouth`.
