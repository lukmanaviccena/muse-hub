#!/usr/bin/env bash
# Pasang semua skill custom dari repo skills-* ke ~/workspace/custom-skills/.
# Sekali jalan untuk setup Muse; aman diulang (menarik commit terbaru main tiap repo).
# usage: bash install-skills.sh [--check]
set -euo pipefail

P="${P:-$HOME/workspace/production-video}"
if [ -f "$P/config/production.env" ]; then . "$P/config/production.env"; fi
DEST="${SKILLS_DEST:-$HOME/workspace/custom-skills}"
SRC="${SKILLS_SOURCES:-$P/sources}"
BASE="${SKILLS_BASE_URL:-https://github.com/lukmanaviccena}"
MODE="${1:-install}"

# repo satu skill: repo:nama_skill (isi repo = isi skill)
ROOT_SKILLS=(
  skills-kuis-anak:kuis_anak
  skills-motion-graphics-explainer:motion_graphics_explainer
  skills-threejs-story-short:threejs_story_short
  skills-vscode-lyric-studio:vscode_lyric_studio
)
# repo banyak skill: repo:folder_induk_di_repo (tiap subfolder ber-skill.yaml jadi satu skill)
MULTI_SKILLS=(
  skills-youtube-agent:skills
  skills-remotion-video:custom-skills
)

mkdir -p "$DEST" "$SRC"

sync_repo() { # repo
  local r=$1
  if [ -d "$SRC/$r/.git" ]; then
    git -C "$SRC/$r" fetch -q --depth 1 origin main
    git -C "$SRC/$r" reset -q --hard FETCH_HEAD
  else
    git clone -q --depth 1 "$BASE/$r.git" "$SRC/$r"
  fi
}

check_skill() { # folder name
  local d=$1 name=$2 yname k
  if [ ! -f "$d/skill.yaml" ] || [ ! -f "$d/SKILL.md" ]; then
    echo "GAGAL: $name tanpa skill.yaml/SKILL.md" >&2; return 1
  fi
  if head -1 "$d/SKILL.md" | grep -qx -- '---'; then
    echo "GAGAL: $name SKILL.md masih ber-frontmatter" >&2; return 1
  fi
  yname=$(awk -F': *' '/^name:/{gsub(/"/,"",$2); print $2; exit}' "$d/skill.yaml")
  if [ "$yname" != "$name" ]; then
    echo "GAGAL: $name: name di skill.yaml = $yname" >&2; return 1
  fi
  for k in name title description category include_in_prompt; do
    if ! grep -q "^$k:" "$d/skill.yaml"; then
      echo "GAGAL: $name tanpa $k di skill.yaml" >&2; return 1
    fi
  done
  if ! grep -Eq '^include_in_prompt: *(true|false)$' "$d/skill.yaml"; then
    echo "GAGAL: $name include_in_prompt bukan boolean" >&2; return 1
  fi
  return 0
}

sub_names() { # repo folder_induk -> daftar nama skill
  git -C "$SRC/$1" ls-tree -r --name-only HEAD \
    | grep "^$2/[^/]*/skill\.yaml$" | cut -d/ -f2 | sort
}

install_one() { # repo subdir(- = root) name
  local r=$1 sub=$2 name=$3 tmp dir
  tmp=$(mktemp -d)
  if [ "$sub" = "-" ]; then
    git -C "$SRC/$r" archive HEAD | tar -x -C "$tmp"
    dir="$tmp"
  else
    git -C "$SRC/$r" archive HEAD "$sub" | tar -x -C "$tmp"
    dir="$tmp/$sub"
  fi
  check_skill "$dir" "$name"
  rm -rf "${DEST:?}/$name"
  mkdir -p "$DEST/$name"
  cp -R "$dir/." "$DEST/$name/"
  rm -rf "$tmp"
  echo "  $name"
}

if [ "$MODE" = "--check" ]; then
  n=0; fail=0
  for pair in "${ROOT_SKILLS[@]}"; do
    if check_skill "$DEST/${pair#*:}" "${pair#*:}"; then n=$((n+1)); else fail=1; fi
  done
  for pair in "${MULTI_SKILLS[@]}"; do
    r=${pair%%:*}; sub=${pair#*:}
    if [ ! -d "$SRC/$r/.git" ]; then echo "GAGAL: $SRC/$r belum di-clone" >&2; exit 1; fi
    for name in $(sub_names "$r" "$sub"); do
      if check_skill "$DEST/$name" "$name"; then n=$((n+1)); else fail=1; fi
    done
  done
  if [ "$fail" != 0 ]; then echo "GAGAL: ada skill belum benar di $DEST" >&2; exit 1; fi
  echo "OK: $n skill terpasang dan valid di $DEST"
  exit 0
fi

for pair in "${ROOT_SKILLS[@]}"; do
  r=${pair%%:*}; name=${pair#*:}
  echo "$r"
  sync_repo "$r"
  install_one "$r" - "$name"
done
for pair in "${MULTI_SKILLS[@]}"; do
  r=${pair%%:*}; sub=${pair#*:}
  echo "$r"
  sync_repo "$r"
  for name in $(sub_names "$r" "$sub"); do
    install_one "$r" "$sub/$name" "$name"
  done
done
echo "Selesai. Verifikasi: bash $(basename "$0") --check"
