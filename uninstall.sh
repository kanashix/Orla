#!/usr/bin/env bash
set -euo pipefail

main() {
    local target=${XDG_DATA_HOME:-"${HOME:?}/.local/share"}
    if (( EUID == 0 )) || [[ $target != /* || $target == / ]]; then
        echo "Use uma conta comum e um diretório de dados absoluto." >&2
        return 1
    fi
    target=$(realpath -m -- "$target")
    [[ $target != / ]] || return 1
    local path answer parent
    local widgets=("$target"/plasma/plasmoids/{local.orla.panel,br.local.orla.clock,br.local.orla.dates,br.local.orla.monitor,br.local.orla.music})
    local files=("$target/icons/hicolor/scalable/apps/local.orla.panel.svg"
                 "$target"/locale/{pt_BR,pt,es,fr,de}/LC_MESSAGES/orla.mo)
    local found=0
    for path in "${widgets[@]}" "${files[@]}"; do
        if [[ -e $path || -L $path ]]; then
            parent=${path%/*}
            if [[ $(realpath -m -- "$parent") != "$parent" ]]; then
                echo "Remoção interrompida. Verifique o link simbólico em $parent." >&2
                return 1
            fi
            found=1
        fi
    done
    if (( ! found )); then
        echo "Nenhuma instalação do Orla encontrada em $target."
        return 0
    fi
    echo "Remover os pacotes dos widgets do Orla, o ícone e as traduções de $target?"
    if ! read -r -p "Confirmar [s/N] " answer </dev/tty || [[ $answer != [sS] ]]; then
        echo "Desinstalação cancelada."
        return 0
    fi
    rm -rf -- "${widgets[@]}"
    rm -f -- "${files[@]}"
    echo "Orla desinstalado. Encerre a sessão e entre novamente."
}

main
