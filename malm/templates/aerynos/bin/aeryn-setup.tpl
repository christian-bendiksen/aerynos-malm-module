#!/usr/bin/env bash
# One-shot AerynOS packaging bootstrap, per
# https://aerynos.dev/packaging/workflow/prerequisites/
# Safe to re-run: every stage skips when already satisfied.
set -euo pipefail

recipes_root="{{recipes-root:text}}"
recipes_git_url="{{recipes-git-url:text}}"
root_subid_range="{{root-subid-range:text}}"
user_subid_range="{{user-subid-range:text}}"
local_repo_index="{{local-repo-index:text}}"
local_repo_root="$(dirname "$local_repo_index")"
local_repo_name="{{local-name:text}}"
local_repo_priority="{{local-priority:int}}"
helpers_loader="$HOME/.bashrc.d/90-aerynos-helpers.bash"
git_include="$HOME/.config/git/aerynos.gitconfig"

stage() { printf '\n\033[1m==> %s\033[0m\n' "$*"; }
skip()  { printf '  SKIP: %s\n' "$*"; }
warn()  { printf '  \033[33mWARN:\033[0m %s\n' "$*"; }

stage "1/9 build tooling (moss)"
sudo moss sync -u
if command -v boulder >/dev/null 2>&1 && command -v just >/dev/null 2>&1; then
    skip "boulder and just already on PATH (build-essential installed)"
else
    sudo moss it build-essential
fi

stage "2/9 clone recipes repository"
if [ -d "$recipes_root/.git" ]; then
    skip "already cloned: $recipes_root"
else
    mkdir -pv "$(dirname "$recipes_root")"
    git clone "$recipes_git_url" "$recipes_root"
fi

stage "3/9 upstream bash helpers (~/.bashrc.d)"
mkdir -pv "$HOME/.bashrc.d"
if [ -f "$helpers_loader" ]; then
    skip "helpers loader deployed: $helpers_loader"
else
    # Normally Malm deploys this loader; cover running setup before apply.
    printf 'if [ -f "%s/tools/helpers.bash" ]; then\n    . "%s/tools/helpers.bash"\nfi\n' \
        "$recipes_root" "$recipes_root" > "$helpers_loader"
    echo "  created helpers loader: $helpers_loader"
fi

stage "4/9 git hooks and linters (just init)"
(cd "$recipes_root" && just init) || warn "just init failed — re-run it manually in $recipes_root"

stage "5/9 moss binary manifest diff driver (recipes .git/config)"
git -C "$recipes_root" config --local diff.moss.textconv "moss inspect"
git -C "$recipes_root" config --local diff.moss.binary true
echo "  configured [diff \"moss\"] in $recipes_root/.git/config"

stage "6/9 global git include (gone alias)"
if git config --global --get-all include.path 2>/dev/null | grep -Fxq "$git_include"; then
    skip "include.path already contains $git_include"
else
    git config --global --add include.path "$git_include"
    echo "  added include.path $git_include"
fi

stage "7/9 user namespaces for boulder (subuid/subgid)"
sudo touch /etc/subuid /etc/subgid
ensure_subids() {
    account="$1"
    range="$2"
    if grep -q "^${account}:" /etc/subuid || grep -q "^${account}:" /etc/subgid; then
        skip "entries exist for ${account}: $(grep "^${account}:" /etc/subuid /etc/subgid | tr '\n' ' ')"
        warn "if those ranges differ from ${range}, adjust them manually (never stack a second range)"
    else
        sudo usermod --add-subuids "$range" --add-subgids "$range" "$account"
        echo "  added ${range} for ${account}"
    fi
}
ensure_subids root "$root_subid_range"
ensure_subids "$USER" "$user_subid_range"

stage "8/9 local package repository"
if [ -d "$local_repo_root" ]; then
    skip "local repo dir exists: $local_repo_root"
else
    (cd "$recipes_root" && just create-local)
fi
(cd "$recipes_root" && just index-local)

stage "9/9 register local repository with moss"
if moss repo list 2>/dev/null | grep -qE "^\s*-\s*${local_repo_name}\s*="; then
    skip "moss already knows repo '${local_repo_name}': $(moss repo list | grep -E "^\s*-\s*${local_repo_name}\s*=")"
else
    sudo moss repo add "$local_repo_name" "file://$local_repo_index" -p "$local_repo_priority"
    echo "  added moss repo '${local_repo_name}' (file://$local_repo_index, priority $local_repo_priority)"
    echo "  toggle per test cycle with: sudo moss repo enable/disable $local_repo_name"
fi

printf '\n\033[1mDone.\033[0m Next steps:\n'
echo "  - start a new shell so the helpers load (gotoaosrepo, chpkg, ...)"
echo "  - verify with: {{command-prefix:text}}-doctor"
