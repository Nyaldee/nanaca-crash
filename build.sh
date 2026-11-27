#!/usr/bin/env bash
# Compile les portages pour Linux en release et prépare les archives à
# partager :
#   target/Nanaca.Crash.Flash.Linux.tar.gz (Nanaca Crash/nanaca_crash_flash)
#   target/Nanaca.Crash.Android.Linux.tar.gz (Nanaca Crash/nanaca_crash_android)
#   target/Nanaca.Crash.All.Linux.tar.gz (les deux exécutables dans Nanaca Crash/)
# Les archives ne contiennent que les exécutables : chaque joueur fournit
# son propre fichier original (voir README.md).
# Il faut Rust (rustup), pkg-config et la bibliothèque du son ALSA :
#   sudo apt install pkg-config libasound2-dev
# Sous Windows, build_linux.bat lance ce script dans WSL.

set -euo pipefail
cd "$(dirname "$0")"

# Lancé par build_linux.bat, bash n'est ni interactif ni un shell de
# connexion : il ne lit pas ~/.profile ni ~/.bashrc, où rustup ajoute
# ~/.cargo/bin au PATH.
if [ -f "$HOME/.cargo/env" ]; then
    . "$HOME/.cargo/env"
fi

if ! command -v cargo >/dev/null; then
    echo "Rust est introuvable : https://rustup.rs" >&2
    exit 1
fi
if ! pkg-config --exists alsa 2>/dev/null; then
    echo "La bibliothèque du son manque : sudo apt install pkg-config libasound2-dev" >&2
    exit 1
fi

# Un dossier à part : les fichiers de Windows restent dans target/release.
TARGET=target/linux
cargo build --release -p nanaca-crash-flash -p nanaca-crash-android --target-dir "$TARGET"

# Les exécutables dans un dossier au nom du jeu, que l'archive garde : on
# l'extrait sans éparpiller de fichiers. Toutes les archives prennent le
# même dossier : extraites au même endroit, elles se rejoignent.
# package nom-de-l'archive exécutable...
package() {
    local name="target/$1.Linux.tar.gz"
    shift
    tar -czf "$name" -C "$TARGET/release" --transform 's,^,Nanaca Crash/,' "$@"
    echo "$name est prêt."
}

package Nanaca.Crash.Flash nanaca_crash_flash
package Nanaca.Crash.Android nanaca_crash_android
package Nanaca.Crash.All nanaca_crash_flash nanaca_crash_android
