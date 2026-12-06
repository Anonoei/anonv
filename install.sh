# AnoNV installer
# (C) Anonoei, Licenced under the MIT license

AINST_SRC="https://github.com/Anonoei/anonv"
AINST_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/nvim/lua/anonv"
# ---------------------- #

# --- bootstrap shared helpers (installed copy, else fetched) --- #
if ! declare -F ash_has &>/dev/null; then
    _ASH_LIB="${ASH_ROOT:-${ASH_PREFIX:-$HOME/.local}/ash}/lib/common.sh"
    if [[ -f "$_ASH_LIB" ]]; then
        source "$_ASH_LIB"
    else
        source <(curl -fsSL "https://raw.githubusercontent.com/${ASH_GH_ORG:-anonoei}/ash-cli/main/lib/common.sh") || { echo "Failed to fetch ash-cli lib" >&2; exit 1; }
    fi
fi
# --------------------------------------------------------------- #

function _show_help {
    echo "AnoNV installer"
    echo ""
    echo "Arguments:"
    echo "  -h|--help..................show this message"
}

function _parse_args {
    if [[ $# -eq 0 ]]; then
        return
    fi
    AINST_ARG=$1
    shift
    case $AINST_ARG in
        -h|--help)
            _show_help
            exit 0
            ;;
        *)
            echo "Unknown argument! $AINST_ARG"
            exit 1
            ;;
    esac
    _parse_args "$@"
}

function anonv_pre {
    ash_backup_path "${AINST_ROOT}"
}
function anonv_post {
    echo "Writing nvim/init.lua"
    if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.vim" ]; then
        mv "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.vim" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.vim-bak"
    fi
    if [ -f "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.lua" ]; then
        mv "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.lua" "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.lua-bak"
    fi

    echo "require('anonv')" > "${XDG_CONFIG_HOME:-$HOME/.config}/nvim/init.lua"

    echo "Please install dependencies, or neovim will throw errors"
}

if [ "${BASH_SOURCE[0]}" -ef "$0" ]
then
    _parse_args "$@"
    echo '     ___                _   ___    __'
    echo '    /   |  ____  ____  / | / / |  / /'
    echo '   / /| | / __ \/ __ \/  |/ /| | / / '
    echo '  / ___ |/ / / / /_/ / /|  / | |/ /  '
    echo ' /_/  |_/_/ /_/\____/_/ |_/  |___/   '
    ash_require git || exit 10

    anonv_pre
    echo "Cloning AnoNV..."
    ash_git_clone_or_update "$AINST_SRC" "${AINST_ROOT}"
    anonv_post
fi
