#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
root=$(mktemp -d)
trap 'rm -rf -- "${root:?}"' EXIT
if command -v cygpath >/dev/null; then root=$(cygpath -m "$root"); fi
export PYTHONDONTWRITEBYTECODE=1 P="$root/core" SKILLS_SOURCES="$root/cache" SKILLS_DEST="$root/custom"
mkdir "$SKILLS_DEST"
installer() { bash install-skills.sh "$@" --json; }
reject() { if installer "$@" > "$root/error"; then echo "Salah lolos: $*"; exit 1; fi; }
seed() {
  local gitdir="$root/$1" commit=$2 sub=$3 count=$4
  git init -q "$gitdir"
  git -C "$gitdir" fetch -q --depth=1 "$SKILLS_BASE_URL/$1.git" "$commit"
  if ((count == 1)); then
    mkdir "$SKILLS_DEST/$sub"
    git -C "$gitdir" archive "$commit" | tar xf - -C "$SKILLS_DEST/$sub"
  else
    git -C "$gitdir" archive "$commit" "$sub" | tar xf - --strip-components=1 -C "$SKILLS_DEST"
  fi
}
export SKILLS_BASE_URL=${SKILLS_BASE_URL:-https://github.com/lukmanaviccena}
installer >/dev/null
installer --check | grep -q 'OK: 17'
installer >/dev/null
mv "$SKILLS_DEST/motion_reels_studio" "$root/reels"
python3 - "$root/.custom-muse/manifest.json" <<'PY'
import json, sys
from pathlib import Path
path = Path(sys.argv[1])
data = json.loads(path.read_text())
del data['skills']['motion_reels_studio'], data['revisions']['skills-motion-reels-studio']
path.write_text(json.dumps(data))
PY
installer --plan-upgrade | python3 -c 'import json,sys; p=json.load(sys.stdin); assert p["install"]==["motion_reels_studio"] and not any(p[k] for k in ("update","archive","conflicts"))'
installer --upgrade >/dev/null
installer --check >/dev/null
echo keep > "$SKILLS_DEST/motion_reels_studio/mine"
reject --rollback
mv "$SKILLS_DEST/motion_reels_studio/mine" "$root/mine-reels"
installer --rollback
test ! -e "$SKILLS_DEST/motion_reels_studio"
installer >/dev/null
installer --check >/dev/null
mv "$SKILLS_DEST" "$root/clean"
export SKILLS_DEST="$root/legacy"
mkdir "$SKILLS_DEST"
seed skills-kuis-anak c2b0a51b11bf4997f641bb9febd9e75c1dad1d02 kuis_anak 1
seed skills-motion-graphics-explainer a085befacd63d52437be951b186bb220c6ce49ee motion_graphics_explainer 1
seed skills-threejs-story-short 32778bbd30b236847351284acdaa4308fb9bf066 threejs_story_short 1
seed skills-vscode-lyric-studio 354d8ddaa811de9282556dbf43be6a27e7115b29 vscode_lyric_studio 1
seed skills-youtube-agent f5922391501481f5327d617dd85cdebb4c243dbe skills 11
seed skills-remotion-video 03fcc6fae7ea335b1e8ec2cb45f498d4cc319d39 custom-skills 50
count() { test "$(find "$SKILLS_DEST" -name skill.yaml | wc -l)" -eq "$1"; }
count 65
mkdir "$SKILLS_DEST/extra"
echo keep > "$SKILLS_DEST/extra/mine"
export SKILLS_BASE_URL=https://offline.invalid
reject --check
reject
installer --plan-upgrade > "$root/plan"
python3 -c 'import json,sys; p=json.load(open(sys.argv[1])); assert len(p["archive"])==50 and len(p["update"])==15 and p["install"]==["motion_reels_studio","remotion_video"]' "$root/plan"
count 65
echo keep > "$SKILLS_DEST/kuis_anak/mine"
reject --upgrade
count 65
mv "$SKILLS_DEST/kuis_anak/mine" "$root/mine"
installer --upgrade >/dev/null
installer --check >/dev/null
count 17
mkdir "$SKILLS_DEST/remotion_berita_ringkas"
reject --check
rmdir "$SKILLS_DEST/remotion_berita_ringkas"
echo keep > "$SKILLS_DEST/remotion_video/mine"
reject --rollback
mv "$SKILLS_DEST/remotion_video/mine" "$root/mine2"
installer --rollback
count 65
installer --plan-upgrade > "$root/again"
cmp "$root/plan" "$root/again"
state="$root/.legacy-muse"
installer --upgrade >/dev/null
run=$(python3 -c 'import json,sys;print(json.load(open(sys.argv[1]))["backup"])' "$state/manifest.json")
cp "$state/$run/record.json" "$state/pending.json"
mv "$SKILLS_DEST/kuis_anak" "$state/$run/after/"
reject --check
installer --rollback
count 65
grep -qx keep "$SKILLS_DEST/extra/mine"
echo 'PASS: install, resume, offline, migration, conflicts, rollback, recovery'
