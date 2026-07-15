#!/usr/bin/env bash
# Read-only check of the AerynOS packaging prerequisites
# (https://aerynos.dev/packaging/workflow/prerequisites/).
set -uo pipefail

recipes_root="{{recipes-root:text}}"
local_repo_index="{{local-repo-index:text}}"
local_repo_name="{{local-name:text}}"
boulder_profile="$HOME/.config/boulder/profile.d/{{boulder-profile-name:text}}.kdl"
helpers_loader="$HOME/.bashrc.d/90-aerynos-helpers.bash"
git_include="$HOME/.config/git/aerynos.gitconfig"

fails=0
warns=0
ok()   { printf '  \033[32m✓\033[0m %s\n' "$*"; }
bad()  { printf '  \033[31m✗\033[0m %s\n' "$*"; fails=$((fails + 1)); }
warn() { printf '  \033[33m!\033[0m %s\n' "$*"; warns=$((warns + 1)); }

echo "{{command-prefix:text}}-doctor — AerynOS packaging prerequisites"
echo

for tool in moss boulder just git; do
    if command -v "$tool" >/dev/null 2>&1; then
        ok "$tool on PATH"
    else
        bad "$tool not found — run: sudo moss it build-essential"
    fi
done

if [ -d "$recipes_root/.git" ]; then
    ok "recipes cloned: $recipes_root"
else
    bad "recipes repo missing: $recipes_root — run {{command-prefix:text}}-setup"
fi

if [ -f "$helpers_loader" ]; then
    ok "bash helpers loader deployed: $helpers_loader"
else
    bad "bash helpers loader missing: $helpers_loader — apply the packaging profile with Malm"
fi

if [ -d "$recipes_root/.git" ]; then
    # -L: `just init` installs hooks as symlinks into tools/; follow them so
    # -type f/-perm test the target script, not the link itself.
    if git -C "$recipes_root" config --local --get commit.template >/dev/null 2>&1 \
        || find -L "$recipes_root/.git/hooks" -maxdepth 1 -type f ! -name '*.sample' -perm -u+x 2>/dev/null | grep -q .; then
        ok "git hooks initialized (just init)"
    else
        warn "no git hooks/commit template — run: just init (in $recipes_root)"
    fi

    if [ "$(git -C "$recipes_root" config --local --get diff.moss.textconv 2>/dev/null)" = "moss inspect" ]; then
        ok "moss diff driver configured"
    else
        warn "moss diff driver not set — run {{command-prefix:text}}-setup"
    fi
fi

if git config --global --get-all include.path 2>/dev/null | grep -Fxq "$git_include" \
    && [ -n "$(git config --get alias.gone 2>/dev/null)" ]; then
    ok "git gone alias active (via $git_include)"
else
    warn "git gone alias not wired — run {{command-prefix:text}}-setup"
fi

user="$(id -un)"
subids_ok=1
for account in root "$user"; do
    for f in /etc/subuid /etc/subgid; do
        grep -q "^${account}:" "$f" 2>/dev/null || subids_ok=0
    done
done
if [ "$subids_ok" -eq 1 ]; then
    ok "subuid/subgid entries for root and $user"
else
    warn "incomplete subuid/subgid entries — boulder build isolation will fail; run {{command-prefix:text}}-setup"
fi

if [ -f "$boulder_profile" ]; then
    ok "boulder profile: $boulder_profile"
else
    bad "boulder profile missing: $boulder_profile — apply the packaging profile with Malm"
fi

if [ -f "$local_repo_index" ]; then
    ok "local repo index: $local_repo_index"
else
    warn "no local repo index yet — run: just index-local (in $recipes_root)"
fi

if moss repo list 2>/dev/null | grep -qE "^\s*-\s*${local_repo_name}\s*="; then
    ok "moss repo '${local_repo_name}' registered"
else
    warn "moss repo '${local_repo_name}' not registered — run {{command-prefix:text}}-setup"
fi

if command -v fish >/dev/null 2>&1; then
    if [ -f "$HOME/.config/fish/functions/gotoaosrepo.fish" ] && [ -f "$HOME/.config/fish/conf.d/aerynos.fish" ]; then
        ok "fish helper bridge deployed"
    else
        warn "fish helper bridge missing — apply the packaging profile with Malm"
    fi
fi

echo
if [ "$fails" -gt 0 ]; then
    echo "$fails problem(s), $warns warning(s)"
    exit 1
fi
echo "environment OK ($warns warning(s))"
