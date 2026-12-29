#!/usr/bin/env bash
set -euo pipefail

if (( EUID != 0 )); then
    printf '%s\n' 'Relance ce script avec sudo depuis le terminal de ta session.' >&2
    exit 1
fi

source_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/ryu-ink" && pwd)
theme_dir=/usr/share/plymouth/themes/ryu-ink
config=/etc/plymouth/plymouthd.conf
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
