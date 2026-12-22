#!/usr/bin/env bash
# Pasang semua skill custom dari repo skills-* ke ~/workspace/custom-skills/.
# Folder unggahan tanpa .git dipakai langsung.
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
  elif [ -d "$SRC/$r" ]; then
    echo "  pakai folder unggahan $SRC/$r" >&2
  else
    if ! GIT_TERMINAL_PROMPT=0 git clone -q --depth 1 --branch main "$BASE/$r.git" "$SRC/$r"; then
      echo "GAGAL clone $BASE/$r.git. Repo privat: unggah foldernya ke $SRC/$r lalu ulangi skrip ini." >&2
      return 1
    fi
  fi
}

check_skill() { # folder name
  local d=$1 name=$2 yname k
  [[ $name =~ ^[a-z][a-z0-9_]*$ ]] || { echo "GAGAL: nama skill tidak valid: $name" >&2; return 1; }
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
  if [ -d "$SRC/$1/.git" ]; then
    git -C "$SRC/$1" ls-tree -r --name-only HEAD \
      | grep "^$2/[^/]*/skill\.yaml$" | cut -d/ -f2 | sort
  else
    find "$SRC/$1/$2" -mindepth 2 -maxdepth 2 -name skill.yaml -print \
      | while read -r f; do basename "$(dirname "$f")"; done | sort
  fi
}

install_one() { # repo subdir(- = root) name
  local r=$1 sub=$2 name=$3 tmp="" dir
  if [ -d "$SRC/$r/.git" ]; then
    tmp=$(mktemp -d)
    if [ "$sub" = "-" ]; then
      git -C "$SRC/$r" archive HEAD | tar -x -C "$tmp"
      dir="$tmp"
    else
      git -C "$SRC/$r" archive HEAD "$sub" | tar -x -C "$tmp"
      dir="$tmp/$sub"
    fi
  else
    dir="$SRC/$r"
    if [ "$sub" != "-" ]; then dir="$SRC/$r/$sub"; fi
  fi
  check_skill "$dir" "$name"
  rm -rf "${DEST:?}/$name"
  mkdir -p "$DEST/$name"
  cp -R "$dir/." "$DEST/$name/"
  if [ -n "$tmp" ]; then rm -rf "$tmp"; fi
  echo "  $name"
}

if [ "$MODE" = "--check" ]; then
  n=0; fail=0
  for pair in "${ROOT_SKILLS[@]}"; do
    if check_skill "$DEST/${pair#*:}" "${pair#*:}"; then n=$((n+1)); else fail=1; fi
  done
  for pair in "${MULTI_SKILLS[@]}"; do
    r=${pair%%:*}; sub=${pair#*:}
    names=$(sub_names "$r" "$sub" || true)
    if [ -z "$names" ]; then echo "GAGAL: sumber $r tidak ada atau kosong di $SRC" >&2; fail=1; continue; fi
    while IFS= read -r name; do
      if check_skill "$DEST/$name" "$name"; then n=$((n+1)); else fail=1; fi
    done <<< "$names"
  done
  if [ "$fail" != 0 ]; then echo "GAGAL: ada skill belum benar di $DEST" >&2; exit 1; fi
  (( n == 65 )) || { echo "GAGAL: hanya $n dari 65 skill terverifikasi" >&2; exit 1; }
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
  names=$(sub_names "$r" "$sub")
  while IFS= read -r name; do
    install_one "$r" "$sub/$name" "$name"
  done <<< "$names"
done
echo "Selesai. Verifikasi: bash $(basename "$0") --check"
