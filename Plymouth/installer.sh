#!/usr/bin/env bash
set -euo pipefail

if (( EUID != 0 )); then
    printf '%s\n' 'Relance ce script avec sudo depuis le terminal de ta session.' >&2
    exit 1
fi

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/ryu-ink" && pwd)
theme_dir=/usr/share/plymouth/themes/ryu-ink
config=/etc/plymouth/plymouthd.conf

# CachyOS et Arch : l’image de démarrage est faite par mkinitcpio, pas par dracut.
installer_mkinitcpio() {
    # Pas de « local » : le nettoyage s’exécute après la fin de la fonction.
    hooks_file=/etc/mkinitcpio.conf
    committed=false
    if [[ ! -f /usr/lib/plymouth/two-step.so ]]; then
        printf '%s\n' 'Le module Plymouth two-step est introuvable : installer le paquet plymouth.' >&2
        exit 1
    fi
    for file in ryu-ink.plymouth background.png throbber-0032.png entry.png; do
        test -s "$source_dir/$file"
    done
    # Un fichier de mkinitcpio.conf.d qui définit HOOKS l’emporte sur mkinitcpio.conf.
    for file in /etc/mkinitcpio.conf.d/*.conf; do
        if [[ -f $file ]] && grep -qE '^[[:space:]]*HOOKS=' "$file"; then hooks_file=$file; fi
    done
    hooks=$(HOOKS=(); source "$hooks_file" >/dev/null; printf '%s ' "${HOOKS[@]}")

    work_dir=$(mktemp -d)
    previous_theme=$(plymouth-set-default-theme)
    cp -p -- "$hooks_file" "$work_dir/hooks.before"
    if [[ -f $config ]]; then cp -p -- "$config" "$work_dir/plymouthd.conf.before"; fi
    annuler() {
        local status=$?
        if [[ $committed == false ]]; then
            cp -p -- "$work_dir/hooks.before" "$hooks_file"
            if [[ -f $work_dir/plymouthd.conf.before ]]; then cp -p -- "$work_dir/plymouthd.conf.before" "$config"; fi
            printf '%s\n' 'Échec : la configuration précédente est rétablie, l’image de démarrage n’a pas été changée.' >&2
        fi
        rm -rf -- "$work_dir"
        exit "$status"
    }
    trap annuler EXIT

    install -d -m 0755 "$theme_dir"
    install -m 0644 "$source_dir/ryu-ink.plymouth" "$source_dir/"*.png "$theme_dir/"
    plymouth-set-default-theme ryu-ink
    test "$(plymouth-set-default-theme)" = ryu-ink

    if [[ " $hooks" != *' plymouth '* ]]; then
        # Juste après systemd ou udev : avant la demande du mot de passe d’un disque chiffré.
        sed -i -E '/^[[:space:]]*HOOKS=/ s/([( ])(systemd|udev)([ )])/\1\2 plymouth\3/' "$hooks_file"
        hooks=$(HOOKS=(); source "$hooks_file" >/dev/null; printf '%s ' "${HOOKS[@]}")
        if [[ " $hooks" != *' plymouth '* ]]; then
            printf 'Ajouter « plymouth » à HOOKS dans %s, puis relancer.\n' "$hooks_file" >&2
            exit 1
        fi
        printf 'Module « plymouth » ajouté dans %s.\n' "$hooks_file"
    fi

    # Une image d’essai d’abord : celles du démarrage ne sont refaites que si elle est bonne.
    for file in /usr/lib/modules/*/pkgbase; do
        if [[ -f $file ]]; then kernel=$(basename -- "$(dirname -- "$file")"); fi
    done
    [[ -n ${kernel:-} ]] || { printf '%s\n' 'Aucun noyau installé trouvé.' >&2; exit 1; }
    printf 'Image d’essai pour %s…\n' "$kernel"
    # Des modules facultatifs absents donnent un code d’erreur : c’est le contenu qui est jugé.
    /usr/bin/mkinitcpio -k "$kernel" -g "$work_dir/essai.img" > "$work_dir/journal" 2>&1 || true
    if ! lsinitcpio "$work_dir/essai.img" > "$work_dir/listing" 2>/dev/null; then
        tail -n 20 "$work_dir/journal" >&2
        exit 1
    fi
    for file in plymouth/two-step.so themes/ryu-ink/ryu-ink.plymouth themes/ryu-ink/background.png themes/ryu-ink/throbber-0032.png; do
        if ! grep -qF "$file" "$work_dir/listing"; then
            printf 'Absent de l’image d’essai : %s\n' "$file" >&2
            exit 1
        fi
    done

    # À partir d’ici des images contiennent le thème : la configuration n’est plus annulée.
    committed=true
    if command -v limine-mkinitcpio >/dev/null; then
        limine-mkinitcpio
    else
        /usr/bin/mkinitcpio -P
    fi
    printf 'Ryū Ink est actif. Ancien thème %s.\n' "$previous_theme"
    if ! grep -qw splash /proc/cmdline; then
        printf '%s\n' 'Ajouter « quiet splash » aux options du noyau pour voir l’écran de démarrage.'
    fi
}

if ! command -v dracut >/dev/null && command -v mkinitcpio >/dev/null; then
    installer_mkinitcpio
    exit 0
fi

kernel=$(uname -r)
current_image=/boot/initramfs-$kernel.img

# Une mise à jour peut avoir installé un noyau qui ne sert qu’au prochain démarrage :
# son initramfs doit recevoir le thème, comme celui du noyau en cours.
kernels=("$kernel")
for modules in /lib/modules/*/; do
    candidate=$(basename -- "$modules")
    [[ $candidate != "$kernel" && -f /boot/initramfs-$candidate.img ]] || continue
    newest=$(printf '%s\n' "$kernel" "$candidate" | sort -V | tail -n 1)
    if [[ $newest == "$candidate" ]]; then
        kernels+=("$candidate")
    fi
done

for command in plymouth-set-default-theme dracut lsinitrd restorecon; do
    command -v "$command" >/dev/null
done
if [[ ! -f $current_image || ! -f /usr/lib64/plymouth/two-step.so ]]; then
    printf '%s\n' "L’initramfs du noyau en cours ou le module Plymouth two-step est introuvable." >&2
    exit 1
fi
for asset in ryu-ink.plymouth background.png throbber-0032.png entry.png; do
    test -s "$source_dir/$asset"
done

previous_theme=$(plymouth-set-default-theme)
work_dir=$(mktemp -d /boot/.ryu-ink.XXXXXX)
committed=false
cleanup() {
    local status=$?
    if [[ $committed == false && -f $work_dir/plymouthd.conf.before ]]; then
        cp -p -- "$work_dir/plymouthd.conf.before" "$config"
        restorecon "$config"
    fi
    rm -f -- "$work_dir/plymouthd.conf.before" "$work_dir/initramfs.img" "$work_dir/listing"
    rmdir -- "$work_dir"
    exit "$status"
}
trap cleanup EXIT
cp -p -- "$config" "$work_dir/plymouthd.conf.before"

install -d -m 0755 "$theme_dir"
install -m 0644 "$source_dir/ryu-ink.plymouth" "$source_dir/"*.png "$theme_dir/"
restorecon -R "$theme_dir"
plymouth-set-default-theme ryu-ink
test "$(plymouth-set-default-theme)" = ryu-ink

for target in "${kernels[@]}"; do
    target_image=/boot/initramfs-$target.img
    printf "Reconstruction de l’initramfs pour %s…\n" "$target"
    dracut --force --kver "$target" "$work_dir/initramfs.img"
    lsinitrd "$work_dir/initramfs.img" > "$work_dir/listing"
    lsinitrd -f /etc/plymouth/plymouthd.conf "$work_dir/initramfs.img" | grep -Fx 'Theme=ryu-ink'
    for asset in ryu-ink.plymouth background.png throbber-0032.png entry.png; do
        grep -F "/plymouth/themes/ryu-ink/$asset" "$work_dir/listing"
    done
    grep -F '/plymouth/two-step.so' "$work_dir/listing"

    chmod --reference="$target_image" "$work_dir/initramfs.img"
    mv -fT -- "$work_dir/initramfs.img" "$target_image"
    # Une image en place contient déjà le thème : la configuration ne doit plus être annulée.
    committed=true
    restorecon "$target_image"
done
printf 'Ryū Ink est actif pour : %s. Ancien thème %s.\n' "${kernels[*]}" "$previous_theme"
