function chpkg --description "cd to a recipe directory (upstream helpers.bash)"
    set -l helpers "{{recipes-root:text}}/tools/helpers.bash"
    if not test -f $helpers
        echo "chpkg: $helpers not found — run aeryn-setup first" >&2
        return 1
    end
    # Let the upstream bash helper resolve the directory, then cd natively.
    set -l dir (bash -c 'source "$1" >/dev/null 2>&1; chpkg "$2" >/dev/null 2>&1 && pwd' -- $helpers $argv[1])
    if test -n "$dir"
        cd $dir
    else
        echo "chpkg: no recipe directory found for '$argv[1]'" >&2
        return 1
    end
end
