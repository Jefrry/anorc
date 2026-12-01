#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd -- "$script_dir/.." && pwd -P)
source "$script_dir/wordpress-dependencies.sh"

usage() { printf '%s\n' 'Usage: bash scripts/setup-local.sh [--env-only] [--core-language-zip PATH]'; }

env_only=false
language_args=()
while (( $# )); do
    case $1 in
        --env-only) env_only=true; shift ;;
        --core-language-zip)
            [[ $# -ge 2 && -n "$2" ]] || { usage >&2; exit 2; }
            language_args=(--core-language-zip "$2")
            shift 2 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done

if ! "$env_only"; then
    build_code_highlighting
fi

env_file="$repo_root/.env"
if [[ ! -e "$env_file" ]]; then
    node -e '
        const { randomBytes } = require("node:crypto");
        const { writeFileSync } = require("node:fs");
        const secret = () => randomBytes(32).toString("hex");
        try {
            writeFileSync(process.argv[1], `MYSQL_PASSWORD=${secret()}\nMYSQL_ROOT_PASSWORD=${secret()}\n`, { flag: "wx", mode: 0o600 });
            console.log("Created .env with private local database passwords.");
        } catch (error) {
            if (error.code !== "EEXIST") throw error;
            console.log(".env already exists; passwords were preserved.");
        }
    ' -- "$env_file"
else
    printf '%s\n' '.env already exists; passwords were preserved.'
fi

if "$env_only"; then exit 0; fi

bash "$script_dir/install-wordpress-russian-language.sh" "${language_args[@]}"
if valid_editor "$editor_dir"; then exit 0; fi

cache_dir=$(dirname -- "$editor_dir")
mkdir -p -- "$cache_dir"
staging=$(mktemp -d "$cache_dir/.editor.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT
extract_editor '' "$staging"
if ! publish_dependency "$staging/editor" "$editor_dir" && ! valid_editor "$editor_dir"; then
    printf 'Could not install Markup Markdown at %s.\n' "$editor_dir" >&2
    exit 1
fi
