#!/usr/bin/env bash
#
# Links every skill in skills/ into ~/.claude/skills, so Claude Code offers
# each one unprefixed (/merge, /finish) in every project on this machine.
# The links point into this checkout, so an edit here takes effect at once.
#
#   ./install.sh               link the skills
#   ./install.sh --uninstall   remove only the links that point here
#
# An existing skill of the same name that is not this repo's link is left
# alone and reported, never replaced. CLAUDE_SKILLS_DIR overrides the target.

set -euo pipefail

mode="${1:-install}"
if [[ "$mode" != "install" && "$mode" != "--uninstall" ]]; then
  echo "usage: $0 [--uninstall]" >&2
  exit 64
fi

skills_dir="$(cd "$(dirname "$0")/skills" && pwd)"
target_dir="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
mkdir -p "$target_dir"

for skill_path in "$skills_dir"/*/; do
  skill_path="${skill_path%/}"
  name="$(basename "$skill_path")"
  link="$target_dir/$name"
  is_our_link=false
  if [[ -L "$link" && "$(readlink "$link")" == "$skill_path" ]]; then
    is_our_link=true
  fi

  if [[ "$mode" == "--uninstall" ]]; then
    if $is_our_link; then
      rm "$link"
      echo "removed  $name"
    fi
  elif $is_our_link; then
    echo "ok       $name"
  elif [[ -e "$link" || -L "$link" ]]; then
    echo "skipped  $name ($link exists and is not this repo's link)" >&2
  else
    ln -s "$skill_path" "$link"
    echo "linked   $name"
  fi
done
