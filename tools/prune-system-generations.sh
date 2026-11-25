#!/usr/bin/env bash
# Keep the current system and one previous generation for 14 days after a
# profile switch. Use nix-env for deletion so its current-generation guard
# and profile locking still apply. This only removes profile links, not data.
set -euo pipefail

profile=${1:-/nix/var/nix/profiles/system}
mode=${2:-}
if [[ -n "$mode" && "$mode" != --dry-run ]]; then
    echo "Usage: $0 [profile] [--dry-run]" >&2
    exit 1
fi

[[ -L "$profile" ]] || exit 0
prefix="$(basename "$profile")-"
current_link=$(basename "$(readlink "$profile")")
current=${current_link#"$prefix"}
current=${current%-link}
[[ "$current" =~ ^[0-9]+$ ]] || exit 1

generations=()
previous=0
for link in "$profile"-*-link; do
    [[ -L "$link" ]] || continue
    generation=${link#"$profile"-}
    generation=${generation%-link}
    [[ "$generation" =~ ^[0-9]+$ ]] || continue
    generations+=("$generation")
    if (( generation < current && generation > previous )); then
        previous=$generation
    fi
done

# The profile symlink is replaced on a switch, including a rollback. Its
# timestamp starts the fallback window, independently of the build's age.
if (( $(date +%s) - $(stat -c %Y -- "$profile") >= 14 * 24 * 60 * 60 )); then
    previous=0
fi

remove=()
for generation in "${generations[@]}"; do
    if (( generation != current && generation != previous )); then
        remove+=("$generation")
    fi
done

if (( ${#remove[@]} )); then
    options=()
    [[ "$mode" != --dry-run ]] || options+=(--dry-run)
    nix-env --profile "$profile" "${options[@]}" --delete-generations "${remove[@]}"
fi
