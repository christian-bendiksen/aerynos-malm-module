# AerynOS packaging — fish bridge to upstream recipes/tools/helpers.bash.
# Pass-through wrappers only; the logic stays upstream. cd-style helpers
# (gotoaosrepo, chpkg) live in ~/.config/fish/functions/ instead.
if status is-interactive; and test -f "{{recipes-root:text}}/tools/helpers.bash"
    function checkupdate --description "upstream helpers.bash: check for newer upstream version"
        bash -c 'source "{{recipes-root:text}}/tools/helpers.bash"; checkupdate "$@"' -- $argv
    end

    function cpesearch --description "upstream helpers.bash: search CPE identifiers"
        bash -c 'source "{{recipes-root:text}}/tools/helpers.bash"; cpesearch "$@"' -- $argv
    end

    function fix-version-strings --description "upstream helpers.bash: quote versions in stone.yaml"
        bash -c 'source "{{recipes-root:text}}/tools/helpers.bash"; fix-version-strings "$@"' -- $argv
    end

    function fixup-recipe-commit --description "upstream helpers.bash: fixup-commit recipe changes"
        bash -c 'source "{{recipes-root:text}}/tools/helpers.bash"; fixup-recipe-commit "$@"' -- $argv
    end
end
