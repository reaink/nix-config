#!/usr/bin/env bash
# Update versions and hashes for packages outside nixpkgs
#
# Usage:
#   update-hashes.sh [TARGET]
#
# TARGET:
#   all          Update everything (default)
#   orca-ide     Update Orca IDE version and per-platform binary checksums
#   zcode-desktop Update ZCode Desktop version and checksum
#   magpie       Update Magpie version and per-platform binary hashes
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# macOS sed requires an explicit empty string for in-place edit without backup
if [[ "$(uname)" == "Darwin" ]]; then
    SED_INPLACE=(sed -i '')
else
    SED_INPLACE=(sed -i)
fi

TARGET="all"

for arg in "$@"; do
    case "$arg" in
        all|orca-ide|zcode-desktop|magpie) TARGET="$arg" ;;
        -h|--help)
            sed -n '4,11s/^# \{0,1\}//p' "${BASH_SOURCE[0]}"
            exit 0
            ;;
        *) echo "Unknown argument: $arg"; exit 1 ;;
    esac
done

update_orca_ide() {
    local package="$SCRIPT_DIR/pkgs/orca-ide.nix"
    echo "==> Updating Orca IDE..."

    local release
    if ! { command -v gh >/dev/null 2>&1 && release=$(gh api repos/stablyai/orca/releases/latest); }; then
        release=$(curl -fsSL --retry 2 "https://api.github.com/repos/stablyai/orca/releases/latest")
    fi

    local latest_version
    latest_version=$(echo "$release" | jq -er '.tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")')
    echo "  latest: $latest_version"

    # Validate both published digests before changing the Nix expression.
    local linux_checksum darwin_checksum
    linux_checksum=$(echo "$release" | jq -er --arg name "orca-ide_${latest_version}_amd64.deb" '.assets[] | select(.name == $name) | .digest | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")')
    darwin_checksum=$(echo "$release" | jq -er --arg name "Orca-${latest_version}-arm64-mac.zip" '.assets[] | select(.name == $name) | .digest | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")')

    local updated_package
    updated_package=$(sed \
        -e "s|version = \"[^\"]*\"; # Updated by update-hashes.sh (orca-ide)|version = \"${latest_version}\"; # Updated by update-hashes.sh (orca-ide)|" \
        -e "s|sha256 = \"[^\"]*\"; # Updated by update-hashes.sh (orca-ide x86_64-linux)|sha256 = \"${linux_checksum}\"; # Updated by update-hashes.sh (orca-ide x86_64-linux)|" \
        -e "s|sha256 = \"[^\"]*\"; # Updated by update-hashes.sh (orca-ide aarch64-darwin)|sha256 = \"${darwin_checksum}\"; # Updated by update-hashes.sh (orca-ide aarch64-darwin)|" \
        "$package")
    if ! grep -qF "version = \"${latest_version}\"; # Updated by update-hashes.sh (orca-ide)" <<< "$updated_package"; then
        echo "  Error: failed to update Orca IDE version" >&2
        return 1
    fi
    for checksum in "$linux_checksum" "$darwin_checksum"; do
        if ! grep -qF "$checksum" <<< "$updated_package"; then
            echo "  Error: failed to update Orca IDE checksum" >&2
            return 1
        fi
    done
    printf '%s\n' "$updated_package" > "$package"
    echo "==> Orca IDE updated to $latest_version."
}

update_zcode_desktop() {
    local package="$SCRIPT_DIR/pkgs/zcode-desktop.nix"
    local cdn="https://cdn-zcode.z.ai/zcode/electron/releases"
    echo "==> Updating ZCode Desktop..."

    # GitHub Releases lag behind the CDN, so the download page is the version source.
    local page
    page=$(curl -fsSL --retry 2 "https://zcode.z.ai/")
    local latest_version
    latest_version=$({ grep -oE 'releases/[0-9]+\.[0-9]+\.[0-9]+/macos-arm64/' <<< "$page" || true; } \
        | sed -E 's|^releases/([0-9]+\.[0-9]+\.[0-9]+)/.*$|\1|' \
        | sort -t. -k1,1n -k2,2n -k3,3n | tail -1)
    if ! [[ "$latest_version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "  Error: failed to read the latest ZCode Desktop version from zcode.z.ai" >&2
        return 1
    fi
    echo "  latest: $latest_version"

    # The release manifest publishes the zip digest, so no download is needed.
    local manifest checksum
    manifest=$(curl -fsSL --retry 2 "$cdn/${latest_version}/macos-arm64/latest.yml")
    checksum=$(awk -v file="ZCode-${latest_version}-mac-arm64.zip" '
        $2 == "url:" { want = ($3 == file); next }
        want && $1 == "sha512:" { print $2; exit }
    ' <<< "$manifest")
    if ! [[ "$checksum" =~ ^[A-Za-z0-9+/]{86}==$ ]]; then
        echo "  Error: failed to read the ZCode Desktop checksum from the release manifest" >&2
        return 1
    fi

    local updated_package
    updated_package=$(sed \
        -e "s|version = \"[^\"]*\"; # Updated by update-hashes.sh (zcode-desktop)|version = \"${latest_version}\"; # Updated by update-hashes.sh (zcode-desktop)|" \
        -e "s|hash = \"[^\"]*\"; # Updated by update-hashes.sh (zcode-desktop aarch64-darwin)|hash = \"sha512-${checksum}\"; # Updated by update-hashes.sh (zcode-desktop aarch64-darwin)|" \
        "$package")
    if ! grep -qF "version = \"${latest_version}\"; # Updated by update-hashes.sh (zcode-desktop)" <<< "$updated_package"; then
        echo "  Error: failed to update ZCode Desktop version" >&2
        return 1
    fi
    if ! grep -qF "hash = \"sha512-${checksum}\"; # Updated by update-hashes.sh (zcode-desktop aarch64-darwin)" <<< "$updated_package"; then
        echo "  Error: failed to update ZCode Desktop checksum" >&2
        return 1
    fi
    printf '%s\n' "$updated_package" > "$package"
    echo "==> ZCode Desktop updated to ${latest_version}."
}

update_magpie() {
    local package="$SCRIPT_DIR/pkgs/magpie.nix"
    echo "==> Updating Magpie..."

    local release
    if ! { command -v gh >/dev/null 2>&1 && release=$(gh api repos/yetone/magpie/releases/latest 2>/dev/null); }; then
        release=$(curl -fsSL --retry 2 "https://api.github.com/repos/yetone/magpie/releases/latest")
    fi

    local latest_version
    latest_version=$(echo "$release" | jq -er '.tag_name | select(test("^v[0-9]+\\.[0-9]+\\.[0-9]+$")) | ltrimstr("v")')
    echo "  latest: $latest_version"

    # Validate both published digests before changing the Nix expression.
    local linux_hex darwin_hex linux_hash darwin_hash
    linux_hex=$(echo "$release" | jq -er '.assets[] | select(.name == "magpie-linux-amd64") | .digest | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")')
    darwin_hex=$(echo "$release" | jq -er '.assets[] | select(.name == "magpie-darwin-arm64.zip") | .digest | select(test("^sha256:[0-9a-f]{64}$")) | ltrimstr("sha256:")')
    linux_hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$linux_hex")
    darwin_hash=$(nix --extra-experimental-features nix-command hash convert --hash-algo sha256 --to sri "$darwin_hex")
    if ! [[ "$linux_hash" =~ ^sha256-[A-Za-z0-9+/]{43}=$ && "$darwin_hash" =~ ^sha256-[A-Za-z0-9+/]{43}=$ ]]; then
        echo "  Error: invalid SRI hash converted for Magpie" >&2
        return 1
    fi

    local updated_package
    updated_package=$(sed \
        -e "s|version = \"[^\"]*\"; # Updated by update-hashes.sh (magpie)|version = \"${latest_version}\"; # Updated by update-hashes.sh (magpie)|" \
        -e "s|hash = \"[^\"]*\"; # Updated by update-hashes.sh (magpie x86_64-linux)|hash = \"${linux_hash}\"; # Updated by update-hashes.sh (magpie x86_64-linux)|" \
        -e "s|hash = \"[^\"]*\"; # Updated by update-hashes.sh (magpie aarch64-darwin)|hash = \"${darwin_hash}\"; # Updated by update-hashes.sh (magpie aarch64-darwin)|" \
        "$package")
    if ! grep -qF "version = \"${latest_version}\"; # Updated by update-hashes.sh (magpie)" <<< "$updated_package"; then
        echo "  Error: failed to update Magpie version" >&2
        return 1
    fi
    if ! grep -qF "hash = \"${linux_hash}\"; # Updated by update-hashes.sh (magpie x86_64-linux)" <<< "$updated_package"; then
        echo "  Error: failed to update Magpie x86_64-linux hash" >&2
        return 1
    fi
    if ! grep -qF "hash = \"${darwin_hash}\"; # Updated by update-hashes.sh (magpie aarch64-darwin)" <<< "$updated_package"; then
        echo "  Error: failed to update Magpie aarch64-darwin hash" >&2
        return 1
    fi
    printf '%s\n' "$updated_package" > "$package"
    echo "==> Magpie updated to $latest_version."
}

case "$TARGET" in
    all)
        update_orca_ide
        update_zcode_desktop
        update_magpie
        ;;
    orca-ide)
        update_orca_ide
        ;;
    zcode-desktop)
        update_zcode_desktop
        ;;
    magpie)
        update_magpie
        ;;
esac

echo ""
echo "Run 'rebuild' to apply."
