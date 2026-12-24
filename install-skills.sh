#!/usr/bin/env bash
set -euo pipefail
umask 077
P="${P:-$HOME/workspace/production-video}"
PY="$P/python-venv/bin/python"
[[ -x "$PY" ]] || PY=python3
export GIT_TERMINAL_PROMPT=0
exec "$PY" - "$P" "$@" <<'PY'
import argparse, filecmp, os, subprocess, sys, tempfile
from pathlib import Path
try:
    import yaml
except ImportError:
    sys.exit('GAGAL: PyYAML belum tersedia. Selesaikan tahap 3.')

cli = argparse.ArgumentParser(prog='install-skills.sh')
cli.add_argument('root', type=Path)
cli.add_argument('--check', action='store_true')
args = cli.parse_args()
src = Path(os.getenv('SKILLS_SOURCES', args.root / 'sources'))
dest = Path(os.getenv('SKILLS_DEST', Path.home() / 'workspace/custom-skills'))
base = os.getenv('SKILLS_BASE_URL', 'https://github.com/lukmanaviccena').rstrip('/')
repos = [
    ('skills-kuis-anak', 'c2b0a51b11bf4997f641bb9febd9e75c1dad1d02', 'kuis_anak', 1),
    ('skills-motion-graphics-explainer', 'a085befacd63d52437be951b186bb220c6ce49ee', 'motion_graphics_explainer', 1),
    ('skills-threejs-story-short', '32778bbd30b236847351284acdaa4308fb9bf066', 'threejs_story_short', 1),
    ('skills-vscode-lyric-studio', '354d8ddaa811de9282556dbf43be6a27e7115b29', 'vscode_lyric_studio', 1),
    ('skills-youtube-agent', 'f5922391501481f5327d617dd85cdebb4c243dbe', 'skills', 11),
    ('skills-remotion-video', '03fcc6fae7ea335b1e8ec2cb45f498d4cc319d39', 'custom-skills', 50),
]

def require(ok, message):
    if not ok:
        sys.exit('GAGAL: ' + str(message))

def fetch(repo, rev):
    folder = src / repo
    require(not folder.is_symlink(), folder)
    if not folder.exists() and not args.check:
        with tempfile.TemporaryDirectory(dir=src) as tmp:
            clone = Path(tmp) / repo
            subprocess.run(['git', 'init', '-q', clone], check=True)
            subprocess.run(['git', '-C', clone, 'fetch', '-q', '--depth=1', f'{base}/{repo}.git', rev], check=True, timeout=180)
            subprocess.run(['git', '-C', clone, '-c', 'core.autocrlf=false', 'checkout', '-q', '--detach', rev], check=True)
            clone.rename(folder)
    require(folder.is_dir(), f'Sumber tidak tersedia: {folder}')
    if (folder / '.git').exists():
        git = ['git', '-C', folder]
        require(subprocess.check_output(git + ['rev-parse', 'HEAD']).strip().decode() == rev, f'Revisi berbeda: {folder}. Gunakan SKILLS_SOURCES baru.')
        require(not subprocess.check_output(git + ['status', '--porcelain', '--ignored']), f'Sumber berubah: {folder}')
    else:
        print(f'Sumber unggahan tanpa verifikasi Git: {folder}', file=sys.stderr)
    return folder

def files(folder):
    require(folder.is_dir() and not folder.is_symlink(), folder)
    result = {}
    for root, dirs, names in os.walk(folder, onerror=lambda err: sys.exit(str(err))):
        if Path(root) == folder and '.git' in dirs:
            dirs.remove('.git')
        for entry in dirs + names:
            path = Path(root) / entry
            require(not path.is_symlink() and entry != '.git', path)
            if entry in names:
                require(path.is_file(), path)
                result[path.relative_to(folder)] = path
    return result

def validate(folder, name):
    require(name.isascii() and name.isidentifier() and name.islower(), name)
    require(not folder.is_symlink(), folder)
    data = yaml.safe_load((folder / 'skill.yaml').read_text(encoding='utf-8-sig'))
    keys = {'name', 'title', 'description', 'category', 'include_in_prompt'}
    require(isinstance(data, dict) and data.keys() == keys and data['name'] == name, folder)
    require(isinstance(data['include_in_prompt'], bool) and all(isinstance(data[k], str) and data[k].strip() for k in keys - {'include_in_prompt'}), folder)
    body = (folder / 'SKILL.md').read_text(encoding='utf-8-sig').strip()
    require(body and body.splitlines()[0].strip() != '---', folder)

def main():
    require(not src.is_symlink() and not dest.is_symlink(), 'Folder sumber atau tujuan berupa symlink')
    if not args.check:
        src.mkdir(parents=True, exist_ok=True)
        dest.mkdir(parents=True, exist_ok=True)
    plan = {}
    for repo, rev, key, count in repos:
        root = fetch(repo, rev)
        require(not (root / key).is_symlink(), root / key)
        items = [(key, root)] if count == 1 else [(p.parent.name, p.parent) for p in sorted((root / key).glob('*/skill.yaml'))]
        require(len(items) == count, f'{repo}: {len(items)}/{count} skill')
        for name, folder in items:
            require(name not in plan, f'Duplikat: {name}')
            source = files(folder)
            validate(folder, name)
            target = dest / name
            require(not target.is_symlink(), target)
            if target.exists() or args.check:
                current = files(target)
                require(all(k in current and filecmp.cmp(v, current[k], shallow=False) for k, v in source.items()), f'Isi berbeda atau tidak lengkap: {target}. Tidak ditimpa.')
                plan[name] = None
            else:
                plan[name] = source
    require(len(plan) == 65, 'Jumlah skill tidak sesuai')
    for name, source in plan.items():
        if not source:
            continue
        with tempfile.TemporaryDirectory(dir=dest.parent) as tmp:
            stage = Path(tmp) / name
            for rel, path in source.items():
                out = stage / rel
                out.parent.mkdir(parents=True, exist_ok=True)
                out.write_bytes(path.read_bytes())
                out.chmod(path.stat().st_mode & 0o755)
            validate(stage, name)
            require(not (dest / name).exists(), dest / name)
            stage.rename(dest / name)
    print(f'OK: {len(plan)} skill terpasang dan valid di {dest}')

try:
    main()
except (OSError, subprocess.SubprocessError, yaml.YAMLError, UnicodeError) as exc:
    sys.exit(f'GAGAL: {exc}')
PY
