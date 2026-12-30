#!/usr/bin/env bash
set -euo pipefail

main() {
    if (( EUID == 0 )); then
        echo "Execute como usuário comum, sem sudo." >&2
        return 1
    fi
    local tool
    for tool in curl tar; do
        if command -v "$tool" >/dev/null; then continue; fi
        echo "Instale $tool antes de executar o instalador." >&2
        return 1
    done
    if command -v pacman >/dev/null; then
        local packages=(base-devel cmake ninja qt6-base qt6-declarative qt6-5compat
            kwindowsystem kcoreaddons ki18n gettext kirigami plasma-workspace
            plasma5support plasma-pa libksysguard knotifications python python-dbus)
        local missing
        if ! missing=$(pacman -T "${packages[@]}"); then
            [[ -n $missing ]] || return 1
            local needed
            mapfile -t needed <<< "$missing"
            echo "O Pacman pedirá confirmação para instalar as dependências ausentes."
            sudo pacman -S --needed "${needed[@]}" </dev/tty
        fi
    fi

    work=$(mktemp -d)
    work=$(realpath "$work")
    trap 'rm -rf -- "$work"' EXIT
    echo "Baixando o Orla…"
    curl -fsSL --connect-timeout 15 --max-time 120 --retry 2 \
        https://codeload.github.com/kanashix/Orla/tar.gz/refs/heads/main -o "$work/orla.tar.gz"
    tar -xzf "$work/orla.tar.gz" -C "$work"
    cmake -S "$work/Orla-main" -B "$work/build" -G Ninja -DCMAKE_BUILD_TYPE=Release
    cmake --build "$work/build" --parallel 2
    cmake --install "$work/build" --prefix "$work/stage" >/dev/null

    local target=${XDG_DATA_HOME:-"$HOME/.local/share"}
    local file mode
    cd "$work/stage/share"
    # Replace files without truncating a library already mapped by Plasma.
    find . -type f -print0 > "$work/files"
    while IFS= read -r -d '' file; do
        mode=644
        if [[ -x $file ]]; then mode=755; fi
        install -D -C -m "$mode" "$file" "$target/$file"
    done < "$work/files"
    echo "Orla instalado em $target."
    echo "Encerre a sessão e entre novamente. Em Adicionar widgets, procure Orla."
}

main
