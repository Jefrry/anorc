#!/usr/bin/env bash
set -euo pipefail

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)
repo_root=$(cd -- "$script_dir/.." && pwd -P)
source "$script_dir/wordpress-dependencies.sh"

usage() { printf '%s\n' 'Usage: bash scripts/build-ftp-package.sh [--markup-markdown-zip PATH] [--core-language-zip PATH]'; }

editor_zip=
language_args=()
while (( $# )); do
    case $1 in
        --markup-markdown-zip)
            [[ $# -ge 2 && -n "$2" ]] || { usage >&2; exit 2; }
            editor_zip=$2
            shift 2 ;;
        --core-language-zip)
            [[ $# -ge 2 && -n "$2" ]] || { usage >&2; exit 2; }
            language_args=(--core-language-zip "$2")
            shift 2 ;;
        --help|-h) usage; exit 0 ;;
        *) usage >&2; exit 2 ;;
    esac
done

output="$repo_root/dist"
mkdir -p -- "$output"
staging=$(mktemp -d "$output/.ftp.XXXXXXXX")
trap 'rm -rf -- "$staging"' EXIT

bash "$script_dir/install-wordpress-russian-language.sh" "${language_args[@]}"
if [[ -n "$editor_zip" ]] || ! valid_editor "$editor_dir"; then
    extract_editor "$editor_zip" "$staging"
    editor_dir="$staging/editor"
fi
build_code_highlighting

package="$staging/package"
content="$package/wp-content"
mkdir -p -- "$content/themes" "$content/plugins" "$content/mu-plugins"
cp -R -- "$repo_root/theme" "$content/themes/resource-center"
cp -R -- "$repo_root/plugins/resource-center-publications" "$editor_dir/markup-markdown" "$content/plugins/"
cp -- "$repo_root/mu-plugins/local-noindex.php" "$content/mu-plugins/resource-center-noindex.php"
cp -R -- "$repo_root/mu-plugins/resource-center-languages.php" "$repo_root/mu-plugins/resource-center-languages" "$content/mu-plugins/"
cp -R -- "$language_dir" "$content/languages"
cp -- "$repo_root/FTP.md" "$package/"

(
    cd -- "$package"
    if command -v zip >/dev/null 2>&1; then
        zip -qr ../resource-center-ftp.zip FTP.md wp-content
    elif command -v tar.exe >/dev/null 2>&1; then
        tar.exe -a -cf ../resource-center-ftp.zip FTP.md wp-content
    else
        printf '%s\n' 'Install zip to build the FTP package.' >&2
        exit 1
    fi
)

destination="$output/resource-center-ftp.zip"
mv -f -- "$staging/resource-center-ftp.zip" "$destination"
printf '%s\n' "$destination"
