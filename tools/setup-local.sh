#!/bin/sh
# Wire this local checkout into the shell. Does not clone or replace ~/.cbash.
# Usage: cbash cli local
#    or: sh tools/setup-local.sh
# Env: CBASH_DATA_DIR (default ~/.cbash) — templates and data, separate from the code.

set -e

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CBASH_DIR="$REPO_DIR"
CBASH_DATA_DIR="${CBASH_DATA_DIR:-$HOME/.cbash}"

RED='\033[31m'; GREEN='\033[32m'; YELLOW='\033[33m'; BLUE='\033[34m'; RST='\033[0m'
error()   { printf "${RED}Error: %s${RST}\n" "$*" >&2; exit 1; }
info()    { printf "${BLUE}%s${RST}\n" "$*"; }
success() { printf "${GREEN}%s${RST}\n" "$*"; }

[ -f "$CBASH_DIR/cbash.sh" ] || error "cbash.sh not found in $CBASH_DIR"
[ -d "$CBASH_DIR/lib" ] || error "lib/ not found in $CBASH_DIR (not a cbash checkout)"

info "Using local checkout: $CBASH_DIR"
chmod +x "$CBASH_DIR/cbash.sh"

# Copy templates/ into the data dir. Never overwrites existing files.
copy_global_templates() {
    data_dir="$1"
    repo_dir="$2"
    src_dir="${repo_dir}/templates"
    [ -d "$src_dir" ] || return 0
    src_dir="${src_dir%/}"
    find "$src_dir" -type f 2>/dev/null | while IFS= read -r f; do
        [ -n "$f" ] || continue
        rel="${f#"$src_dir"/}"
        dest="$data_dir/$rel"
        if [ ! -f "$dest" ]; then
            dir="${dest%/*}"
            mkdir -p "$dir" && cp "$f" "$dest" && info "Copied to $dest"
        fi
    done
}
info "Data dir: $CBASH_DATA_DIR"
copy_global_templates "$CBASH_DATA_DIR" "$CBASH_DIR"

CBASHRC="${HOME}/.cbashrc"
if [ -f "$CBASHRC" ]; then
    info "Kept existing $CBASHRC"
elif [ -f "$CBASH_DIR/tools/cbashrc.default" ]; then
    cp "$CBASH_DIR/tools/cbashrc.default" "$CBASHRC"
    info "Installed $CBASHRC"
fi

# Point the shell at this checkout. Skip if any cbash.sh source line is already present.
add_to_shell() {
    rc="$1"
    [ -f "$rc" ] || return 0
    grep -q 'cbash.sh' "$rc" 2>/dev/null && return 0
    printf '\n# CBASH CLI (local checkout)\nsource "%s/cbash.sh"\n' "$CBASH_DIR" >> "$rc"
    info "Added to $rc"
}
add_to_shell "$HOME/.zshrc"
add_to_shell "$HOME/.bashrc"
add_to_shell "$HOME/.bash_profile"

success "Local cbash ready: $CBASH_DIR"
printf '%b\n' "${YELLOW}Restart terminal or: source ~/.zshrc${RST}"
printf '%b\n' "${YELLOW}Then try: cbash help${RST}"
