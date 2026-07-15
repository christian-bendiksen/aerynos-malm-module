# What the module deploys

| Destination | Purpose |
|---|---|
| `~/.local/bin/aeryn-setup` | one-shot bootstrap running the docs' steps (idempotent) |
| `~/.local/bin/aeryn-doctor` | read-only prerequisite checks |
| `~/.bashrc.d/90-aerynos-helpers.bash` | loader for the upstream `helpers.bash` in the recipes checkout |
| `~/.config/git/aerynos.gitconfig` | `git gone` alias, wired via `include.path` by `aeryn-setup` |
| `~/.config/boulder/profile.d/local-x86_64.kdl` | volatile upstream + local `file://` repo for builds |
| `~/.config/fish/functions/{gotoaosrepo,chpkg}.fish` | native fish cd-helpers |
| `~/.config/fish/conf.d/aerynos.fish` | fish pass-through wrappers for the remaining bash helpers |

## Overriding defaults

The defaults follow the AerynOS docs (recipes at `~/repos/aerynos/recipes`,
volatile at `https://cdn.aerynos.dev/`, and so on). To change something on one
machine only, drop the override in `~/.config/malm/aerynos-local.kdl` —
it's included last and wins over the repo:

```kdl
profile "packaging" {
    use "aerynos" { with { recipes-root "~/Dev/AerynOS/recipes" } }
}
```
