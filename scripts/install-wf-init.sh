#!/usr/bin/env bash
set -euo pipefail

resolve_script_dir() {
  local src="${BASH_SOURCE[0]}"
  while [ -h "$src" ]; do
    local dir
    dir="$(cd -P "$(dirname "$src")" && pwd)"
    src="$(readlink "$src")"
    if [[ "$src" != /* ]]; then
      src="$dir/$src"
    fi
  done
  cd -P "$(dirname "$src")" && pwd
}

script_dir="$(resolve_script_dir)"
toolkit_root="$(cd "$script_dir/.." && pwd)"
source_script="$toolkit_root/scripts/wf-init.sh"
source_sync_script="$toolkit_root/scripts/wf-sync-rules.sh"
bin_dir="${1:-$HOME/.local/bin}"
target="$bin_dir/wf-init"
sync_target="$bin_dir/wf-sync-rules"

if [ ! -f "$source_script" ]; then
  echo "Missing source script: $source_script"
  exit 1
fi

if [ ! -f "$source_sync_script" ]; then
  echo "Missing source script: $source_sync_script"
  exit 1
fi

mkdir -p "$bin_dir"
ln -sf "$source_script" "$target"
ln -sf "$source_sync_script" "$sync_target"
chmod +x "$source_script"
chmod +x "$source_sync_script"

shell_name="$(basename "${SHELL:-bash}")"
profile="$HOME/.bashrc"
if [[ "$shell_name" == "zsh" ]]; then
  profile="$HOME/.zshrc"
elif [[ "$shell_name" == "fish" ]]; then
  profile="$HOME/.config/fish/config.fish"
  mkdir -p "$(dirname "$profile")"
fi

touch "$profile"

tmp_profile="$(mktemp)"
awk '
  /^# >>> ai-dev workflow >>>$/ { skip = 1; next }
  /^# <<< ai-dev workflow <<<$/ { skip = 0; next }
  skip != 1 { print }
' "$profile" >"$tmp_profile"

{
  cat "$tmp_profile"
  echo "# >>> ai-dev workflow >>>"
  if [[ "$shell_name" == "fish" ]]; then
    echo "set -gx AI_DEV_HOME \"$toolkit_root\""
    echo "fish_add_path \"$bin_dir\""
  else
    echo "export AI_DEV_HOME=\"$toolkit_root\""
    echo "export PATH=\"$bin_dir:\$PATH\""
  fi
  echo "# <<< ai-dev workflow <<<"
} >"$profile"

rm -f "$tmp_profile"

echo "Installed wf-init to: $target"
echo "Installed wf-sync-rules to: $sync_target"
echo "Configured AI_DEV_HOME in: $profile"
echo "AI_DEV_HOME=$toolkit_root"
echo "Restart shell or source profile before using wf-init from PATH."
