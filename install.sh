# AnoNV installer
# shellcheck disable=SC2034  # AINST_* are read by lib/common.sh
# (C) Anonoei, Licenced under the MIT license

# --- bootstrap shared helpers (installed copy, else fetched) --- #
if ! declare -F ash_installer_main &>/dev/null; then
    _ASH_LIB="${ASH_ROOT:-${ASH_PREFIX:-$HOME/.local}/ash}/lib/common.sh"
    [[ -f "$_ASH_LIB" ]] && source "$_ASH_LIB"
    if ! declare -F ash_installer_main &>/dev/null; then
        source <(curl -fsSL "https://raw.githubusercontent.com/${ASH_GH_ORG:-anonoei}/ash-cli/main/lib/common.sh") || { echo "Failed to fetch ash-cli lib" >&2; exit 1; }
    fi
fi
# --------------------------------------------------------------- #

AINST_NAME=anonv
AINST_TITLE=AnoNV
AINST_SRC="${AINST_SRC:-$(ash_gh_url anonv)}"
AINST_ROOT="${XDG_CONFIG_HOME:-$HOME/.config}/nvim/lua/anonv"
AINST_BANNER=(
    '     ___                _   ___    __'
    '    /   |  ____  ____  / | / / |  / /'
    '   / /| | / __ \/ __ \/  |/ /| | / / '
    '  / ___ |/ / / / /_/ / /|  / | |/ /  '
    ' /_/  |_/_/ /_/\____/_/ |_/  |___/   '
)

function anonv_pre {
    ash_backup_path "${AINST_ROOT}"
}
function anonv_post {
    local nvim="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
    mkdir -p "$nvim"
    [[ -f "$nvim/init.vim" ]] && mv "$nvim/init.vim" "$nvim/init.vim-bak"
    # keep an existing init.lua unless it is not ours
    if [[ "$(cat "$nvim/init.lua" 2>/dev/null)" != "require('anonv')" ]]; then
        [[ -f "$nvim/init.lua" ]] && mv "$nvim/init.lua" "$nvim/init.lua-bak"
        echo "Writing nvim/init.lua"
        echo "require('anonv')" > "$nvim/init.lua"
    fi
}
function anonv_done {
    echo "Please install dependencies (ash x anonoei/anonv deps), or neovim will throw errors"
}

if [ "${BASH_SOURCE[0]}" -ef "$0" ]; then
    ash_installer_main "$@"
fi
