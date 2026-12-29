Ryū Katana — thème de curseurs GNOME

Installation depuis le répertoire contenant l’archive
mkdir -p ~/.local/share/icons
tar -xzf Ryu-Katana.tar.gz -C ~/.local/share/icons
gsettings set org.gnome.desktop.interface cursor-theme Ryu-Katana

Le thème garde la taille de pointeur définie par GNOME.
Pour passer à 32 px
gsettings set org.gnome.desktop.interface cursor-size 32

Pour retrouver les paramètres précédents sur cette session
gsettings set org.gnome.desktop.interface cursor-theme WhiteSur-cursors
gsettings set org.gnome.desktop.interface cursor-size 24
