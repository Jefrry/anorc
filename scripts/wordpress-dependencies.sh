# Shared by local setup and FTP packaging. The editor version matches compose.yaml.
markup_markdown_version=4.0.2
wordpress_language_version=6.7.1
language_dir="$repo_root/.dependencies/wordpress-$wordpress_language_version-ru_RU"
editor_dir="$repo_root/.dependencies/markup-markdown-$markup_markdown_version"

build_code_highlighting() {
    node "$script_dir/build-code-highlighting.mjs" || {
        printf '%s\n' 'Could not build code highlighting. Run pnpm install from the repository root.' >&2
        return 1
    }
}

valid_editor() {
    local entry="$1/markup-markdown/markup-markdown.php"
    [[ -f "$entry" ]] && awk -v version="$markup_markdown_version" '
        NR <= 35 && $0 ~ /^[[:space:]]*\*?[[:space:]]*Version:/ {
            sub(/^[[:space:]]*\*?[[:space:]]*Version:[[:space:]]*/, "")
            sub(/[[:space:]]+$/, "")
            if ($0 == version) found = 1
        }
        END { exit !found }
    ' "$entry"
}

extract_editor() {
    local archive=$1 staging=$2
    if [[ -z "$archive" ]]; then
        archive="$staging/markup-markdown.zip"
        curl -fsSL "https://downloads.wordpress.org/plugin/markup-markdown.$markup_markdown_version.zip" -o "$archive" || return 1
    fi
    unzip -q "$archive" -d "$staging/editor" || return 1
    if ! valid_editor "$staging/editor"; then
        printf 'Expected Markup Markdown %s.\n' "$markup_markdown_version" >&2
        return 1
    fi
}

# Rename the extracted directory in one step, including when another run wins the race.
publish_dependency() {
    node -e 'require("node:fs").renameSync(process.argv[1], process.argv[2])' -- "$1" "$2" 2>/dev/null
}
