#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd -- "$script_dir/.." && pwd -P)
source "$script_dir/wordpress-dependencies.sh"

usage() { printf '%s\n' 'Usage: bash scripts/install-wordpress-russian-language.sh [--core-language-zip PATH]'; }

core_language_zip=
case ${1:-} in
    '') ;;
    --help|-h) usage; exit 0 ;;
    --core-language-zip) [[ $# == 2 && -n "$2" ]] || { usage >&2; exit 2; }; core_language_zip=$2 ;;
    *) usage >&2; exit 2 ;;
esac

valid_language_pack() {
    [[ -f "$1/ru_RU.mo" && -f "$1/admin-ru_RU.mo" ]]
}

if valid_language_pack "$language_dir"; then
    exit 0
fi

cache_dir=$(dirname -- "$language_dir")
mkdir -p -- "$cache_dir"
staging=$(mktemp -d "$cache_dir/.language.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT

if [[ -z "$core_language_zip" ]]; then
    core_language_zip="$staging/wordpress-ru_RU.zip"
    curl -fsSL "https://downloads.wordpress.org/release/ru_RU/wordpress-$wordpress_language_version.zip" -o "$core_language_zip"
fi

unzip -q "$core_language_zip" -d "$staging/extracted"
pack="$staging/extracted/wordpress/wp-content/languages"
if ! valid_language_pack "$pack"; then
    pack="$staging/extracted"
fi
if ! valid_language_pack "$pack"; then
    printf '%s\n' 'The ZIP does not contain the Russian WordPress language files.' >&2
    exit 1
fi
if ! publish_dependency "$pack" "$language_dir" && ! valid_language_pack "$language_dir"; then
    printf 'Could not install the Russian language pack at %s.\n' "$language_dir" >&2
    exit 1
fi
