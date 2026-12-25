#!/usr/bin/env bash
set -euo pipefail
umask 077
P="${P:-$HOME/workspace/production-video}"
PY="$P/python-venv/bin/python"
[[ -x "$PY" ]] || PY=python3
export GIT_TERMINAL_PROMPT=0 GIT_NO_LAZY_FETCH=1
exec "$PY" - "$P" "$@" <<'PY'
import argparse, hashlib, json, shutil, os, subprocess, sys, tempfile
from pathlib import Path
try:
    import yaml
except ImportError:
    sys.exit('GAGAL: PyYAML belum tersedia. Selesaikan tahap 3.')

cli = argparse.ArgumentParser(prog='install-skills.sh')
cli.add_argument('root', type=Path)
modes = cli.add_mutually_exclusive_group()
for flag in ('check', 'plan-upgrade', 'upgrade', 'rollback'):
    modes.add_argument('--' + flag, dest='mode', action='store_const', const=flag)
cli.add_argument('--local', action='store_true', help='Pakai ekspor git archive yang cocok dengan checksum rilis')
cli.add_argument('--json', action='store_true')
args = cli.parse_args()
mode = args.mode or 'install'
src = Path(os.getenv('SKILLS_SOURCES', args.root / 'sources'))
dest = Path(os.getenv('SKILLS_DEST', Path.home() / 'workspace/custom-skills'))
base = os.getenv('SKILLS_BASE_URL', 'https://github.com/lukmanaviccena').rstrip('/')
state = dest.with_name('.' + dest.name + '-muse')
manifest = state / 'manifest.json'
pending = state / 'pending.json'

repos = [
    ('skills-kuis-anak', 'a2435cd2a28dbee2269608bc0c9c5ac7476e02e7', 'kuis_anak', '1d8c68c7195488094dc11af661436a7c3a83a9a1a0c6fabbe8e58cc9cd81ad42'),
    ('skills-motion-graphics-explainer', '35f93b38f02985f6bf33668f92490503a75c4510', 'motion_graphics_explainer', '69c4be192a0bc786ce6e38651af76e9f510df9ea936a30804c7e54e7e44d54e1'),
    ('skills-motion-reels-studio', '8071b5cfbb3336e58c03a1b8063dd86b052593d9', 'motion_reels_studio', '836dcd974fdd4a6ba5b604bde1d0af5922ddda74a151e3f80c8088e34042a1c3'),
    ('skills-threejs-story-short', '685ca8ae7df2a76e39623ca6ba2fde2473aa2a05', 'threejs_story_short', '6a4e1316fa6c9a97ace9c7ad0681578230b6e34fee7ee53903d5ac94a94a501c'),
    ('skills-vscode-lyric-studio', '99abd2c3e9649f107d0c92b542aae969ca6944c2', 'vscode_lyric_studio', 'fe20133fe90a2a41f7b06ba5521fd537ce93f2f5d6a65a74573a4e927e9e2c87'),
    ('skills-youtube-agent', 'e9f2cb948efec150ee515257850d954027d51439', 'skills', 'f7afe0767aa4496cd374b5eb2537737e5b4d1aea658732661d2dd39c150e9422'),
    ('skills-remotion-video', 'a6e6a9be2644ffd2e2b0a512cf8f0f4fd590c112', 'custom-skills', 'df77f6a37a203485c30f195246f10f94975b1e0fa913d7a4a95ad36499f24ae8'),
]
legacy = {
    'kuis_anak': '87a94afc4111c477385296ea52569d93070f16b7c75fdad4c371a5918430cb5c',
    'motion_graphics_explainer': '2fffd7385f0cb6345e33b29102fad697211d2b3fc9fd33413f14f2b958020941',
    'remotion_berita_ringkas': '70d0cd7c385a989ef5678555db643469fa2130796bce682533f6f1080304bae2',
    'remotion_bisnis_promo_produk': 'd50efbe669e7161bfbfb349ba293e8a5ca8301d86776472f469f10dae7294a97',
    'remotion_bisnis_testimoni': '1cf5e00dd7c941910b4f1a24445f176f3cb4351f87bb6cdd7c4a0147e43290ff',
    'remotion_edukasi_anak_abc_123': 'a3cccb782406f685bb72d5866b90e4550bbf19e8b14553daf782bbe84547ca47',
    'remotion_edukasi_bahasa_inggris': '298ed4bbf9e396404cc6797669f21a5081c07fc368d98c8becd7a8b298a2a357',
    'remotion_edukasi_coding_pemula': '1bdaa7b982e272d3fa334de73d2a629d3ea483ddbc7150fcc01b61d9238463d7',
    'remotion_edukasi_fakta_unik': 'e39a953ab8b646e727e51f0b0f2b131aa80e416201a29178da703543ae6fe468',
    'remotion_edukasi_geografi_peta': '1d3af31e814bc8871cc047a215186e37ffccd85d25ab2e23fd4c202964c7d908',
    'remotion_edukasi_kuis_interaktif': 'cdca9e8431e661191c9d0245600f996e43d075252bb609a6717a5c44fa31445c',
    'remotion_edukasi_matematika': 'b0cf68431971f0e0479b922270b8afd879c0304791500cee3406637bb85171a1',
    'remotion_edukasi_sains_eksperimen': '8b8584ead3a349870f0f771910d553176b974eb6eb01e496931cc849479eb751',
    'remotion_edukasi_sejarah_dunia': 'b4713dea4d9583170e7ff05ef7b29b1ce837877517248bb0f6559d2c66685926',
    'remotion_edukasi_tips_belajar': '6d05bddb21c2a83786727c46a1df1729deeb6af0221c3798e8ef163fb96713fc',
    'remotion_islami_ayat_harian': 'a60be61ac756643a464b6069ba33a2c0e486bcc4102d2644715b00f306a51ead',
    'remotion_islami_doa_harian': '093f3629ed58eb52daf9dbdbb9e6c6dc3e025cc6c1ff48230b79f60776ac87e4',
    'remotion_islami_dzikir_pagi_petang': '66a06c5f3b611484ddb2e929fbd555e1d04c56a744dc9f80b93572d32322209b',
    'remotion_islami_hadits_pilihan': '683c3369d48c68866a8838808ffcb0c480e7794fad1524a574509d41c5464a8c',
    'remotion_islami_jadwal_sholat': 'e55f999ed34ea01b20f1c5abaef3df8d37bbd2601be5b0b780eb97816784f918',
    'remotion_islami_kisah_nabi': '46d4441328ac53a3fad10fecefada480ef93636d06210ec780b872d1cd2f1fd5',
    'remotion_islami_mutiara_hikmah': '033fdb98471322a190929aafdd628825a118d28892e0b1ea70cf26f571b9b408',
    'remotion_islami_ramadhan': 'd77d4c2ed7932865772c4163fe2140da23fc033b0a3dc62d5aaadca8a5912cc3',
    'remotion_islami_sejarah_islam': 'b577e794d82d4da6a05962de9d9ae3349dc18bfa6aba77ccd84df707d1bb8fca',
    'remotion_islami_tahfidz_anak': '8a89a416595faf58f4c88b32b990916faa1a8a1ff574279f7f93a0b09877b133',
    'remotion_komedi_dubbing_lucu': '14e719d45be75bf9d195071f995483aa9b9ae931aff5210978933a4279bc0e95',
    'remotion_komedi_ekspektasi_realita': '9f3bdc18a76e9424eace25bac546c2aeb114f85550971d27aef76e72092ff6a4',
    'remotion_komedi_karakter_hewan': '02f953e7f0138cd426d67d1aab8e2d00f7dc5d2b478fc731c8506a7a9c12d895',
    'remotion_komedi_meme_reaksi': '4bba739787dc57331068982ee94f7130f0582a237fa4f1af71b535440f719a8b',
    'remotion_komedi_pantun_lucu': '7394b78eeaa8f58873be7e2b70e879710a69040128393254733de98bfb5307eb',
    'remotion_komedi_parodi_iklan': '533e9aa02ee23f0764a60920a218933dc4cb89aea519e6c50b4c764f705b6d86',
    'remotion_komedi_salah_paham': '415b9de4e58c8eada02b94854b688d3c07bef08610327108fe524137b2b533e8',
    'remotion_komedi_sketsa_pendek': '5257584be8b13cbe4be0cb0f90285e848b1bbed590dffe8713d8091c8b974894',
    'remotion_komedi_standup_teks': 'cae20bda4e781adc0dec632596a25c78de5e6a8078279eb7d486a8928588381b',
    'remotion_komedi_tantangan_viral': 'f739e911f287dfb50b11dbb7c622e79cda36e951b5c75f49bd7c98aed46657d6',
    'remotion_komik_chibi_lucu': 'b270638d9ecd6c02b3d603ef5171c0f8f7b3fe324f63456bc80077be1f070402',
    'remotion_komik_dialog_karakter': 'a4447f8c54456c7811b9e2b0fc7154c7d1bee11a9a02a2cfe215baf0814581e4',
    'remotion_komik_fantasi_petualangan': '3560bffb5ce33f8df9b9ffca5bf51f61eda6e4da986a6c1e6a35a022ca775dae',
    'remotion_komik_horor': 'de905bb0cc6db234de36d8fe60123d8d78cd3092eccf496f2d59bc7f7f28e835',
    'remotion_komik_manga_shonen': '90b877a2a374f3013c8448ad0afda34361b22b0975d2a3daaaddfc5802ab8867',
    'remotion_komik_misteri_detektif': 'ed08a55f8998545a7f1c14084609d6d0fa00d347f533f8527f30dea1bb9cf18d',
    'remotion_komik_romansa_sekolah': '55019fbad2459a254a21b793ed484c3c56ece01d4c3ca1a5c0bd96c8b7ab7f13',
    'remotion_komik_strip_panel': '2e0b8c25d6518bf3370c964bd167b56332ffa1b8b3efe69e90dfaca2df45afba',
    'remotion_komik_superhero': '409ced321379cc6c8e31814b49bad03b7fdde1f7ca69e85c5a4e3ecd100bc096',
    'remotion_komik_webtoon_scroll': '236625c1ac84665e243863825e9d79d99b7a400805a44fd871cc05ed15ee04e8',
    'remotion_kuliner_resep': '446092682c7483f27ca32aeeae6e5e6f8db585f954057db5b8634fea56ab627c',
    'remotion_motivasi_quote': 'c406e958f856d4aca017220dbaa8376229aa956984a79440e88e45b8b8526e63',
    'remotion_musik_lirik': '16a7d053d92a13db560e1af2234b6f999d11b2ea596a6e23f1f552131cb125ca',
    'remotion_olahraga_highlight': '03414745e1d38d9122f22a4142609bd30a31d76d746d2e61ae5dc4962e80eb00',
    'remotion_portofolio_personal_branding': '062e14942ad61903feea28e1e453f0f8e5536e1d6905a2f9be1a022a4f923eb3',
    'remotion_undangan_digital': '7fd624b4cd59a227c580b0a36b7923633a30091d2e0c85d26b2c0281d229d1ad',
    'remotion_wisata_destinasi': '7509b6868d9eee4b497c12e9ce57dede4ddfb711ad50bc6c2ded8e1c8bf99c7f',
    'threejs_story_short': 'a0bc9bb063af998856f240f2b7d65abfcc073e98bcf80377677ba7acb87b73d3',
    'vscode_lyric_studio': 'd0921a6a65999772368ba1ed873ace4ebd3987cdb40d0ec99c63d0dc57098d3e',
    'yt_audit': 'bee88308d08f1ae17dab2ae2ac1dbb6e468230d195d871b227c4d62c98ebaf89',
    'yt_chapters': '7b328317704a583eed99070f8e6c52c732aa41f5273503b2abd14ae37cb4b40c',
    'yt_comment': 'f581dc93aa068a377c564d776fe57b83b78d9a54e50ca09d4d1ef618d5a63249',
    'yt_edit': '47948c8068818b1a06a230e68b8a7e226376294b503217614d67d51571fce4db',
    'yt_package': 'a923f84079409327b6a646a7d3434fbb56aa976aaf9c028d2d08c72c6c77b887',
    'yt_plan': '286142cb2ea615a1a4ae677e355741ecaed53ca7d3fe4d57f6be128785048538',
    'yt_retention': '11f8d0d59d118672cedb3b3e7408f93dc5e6b3f10890d634b1ee72f87c01435e',
    'yt_script': 'c15dad3bc1af33e5aa374f8a3ee5289ae3ff2c3650f1746554f75e1ec2ca4f7b',
    'yt_seo': '128ca13553a5060185186c0417497ba56e66062bdef2b0c6b1cb232ccde0d8cd',
    'yt_shorts': '34a9e3c19c830507db4cda3266945f32b286cf028d01286192d7d7056fd799e2',
    'yt_viral': '6a6937bfcf493e5da0ac5fc6dd0bdc026de83770719683e097a008be4b1995b2',
}

added = {'remotion_video', 'motion_reels_studio'}

def require(ok, message):
    if not ok:
        raise ValueError(str(message))

def digest(folder, git=False):
    require(folder.is_dir() and not folder.is_symlink(), folder)
    h = hashlib.sha256()
    def fail(err):
        raise err
    for root, dirs, names in os.walk(folder, onerror=fail):
        if git and folder == Path(root):
            dirs.remove('.git')
        dirs.sort()
        for name in dirs + sorted(names):
            path = Path(root) / name
            require(not path.is_symlink() and name != '.git', path)
            h.update(path.relative_to(folder).as_posix().encode() + b'\0')
            if name in dirs:
                h.update(b'/')
            else:
                require(path.is_file() and path.stat().st_nlink == 1, path)
                content = hashlib.sha256()
                with path.open('rb') as stream:
                    for chunk in iter(lambda: stream.read(262144), b''):
                        content.update(chunk)
                h.update(content.digest())
    return h.hexdigest()

def validate(folder, name):
    require(name.isascii() and name.isidentifier() and name.islower(), name)
    require(not folder.is_symlink(), folder)
    data = yaml.safe_load((folder / 'skill.yaml').read_text(encoding='utf-8-sig'))
    keys = {'name', 'title', 'description', 'category', 'include_in_prompt'}
    require(isinstance(data, dict) and data.keys() == keys and data['name'] == name, folder)
    require(data['include_in_prompt'] is (name in ('kuis_anak', 'motion_graphics_explainer')), f'include_in_prompt salah: {name}')
    require(all(isinstance(data[k], str) and data[k].strip() for k in keys - {'include_in_prompt'}), folder)
    body = (folder / 'SKILL.md').read_text(encoding='utf-8-sig').strip()
    require(body and body.splitlines()[0].strip() != '---', folder)

def fetch(repo, rev, checksum):
    if args.local:
        require('SKILLS_SOURCES' in os.environ, '--local perlu SKILLS_SOURCES')
        folder = src / repo
        require(digest(folder) == checksum, f'Ekspor lokal berbeda: {repo}')
        return folder
    folder = src / f'{repo}-{rev}'
    require(not folder.is_symlink(), folder)
    if not folder.exists():
        require(mode != 'check', f'Cache tidak tersedia: {folder}')
        require(base.startswith(('https://', 'file://')), 'Gunakan HTTPS atau mirror file://')
        src.mkdir(parents=True, exist_ok=True)
        with tempfile.TemporaryDirectory(dir=src) as tmp:
            clone = Path(tmp) / repo
            subprocess.run(['git', 'init', '-q', clone], check=True)
            git = ['git', '-C', clone]
            subprocess.run(git + ['fetch', '-q', '--depth=1', f'{base}/{repo}.git', rev], check=True, timeout=180)
            subprocess.run(git + ['-c', 'core.autocrlf=false', 'checkout', '-q', '--detach', rev], check=True)
            require(digest(clone, git=True) == checksum, repo)
            clone.rename(folder)
    meta = folder / '.git'
    require(meta.is_dir() and not meta.is_symlink(), meta)
    require(subprocess.check_output(['git', '-C', folder, 'rev-parse', 'HEAD']).decode().strip() == rev, folder)
    require(digest(folder, git=True) == checksum, f'Sumber berubah: {folder}')
    return folder


def packages():
    result = {}
    for repo, rev, key, checksum in repos:
        root = fetch(repo, rev, checksum)
        if key in ('skills', 'custom-skills'):
            items = [(p.parent.name, p.parent) for p in sorted((root / key).glob('*/skill.yaml'))]
        else:
            items = [(key, root)]
        for name, folder in items:
            validate(folder, name)
            result[name] = (folder, digest(folder, git=(folder / '.git').is_dir()))
    require(set(result) == {n for n in legacy if not n.startswith('remotion_')} | added, 'Daftar skill berbeda')
    package = result['remotion_video'][0]
    presets = list(package.glob('presets/*/*.md'))
    categories = {'islami','edukasi','komik','komedi','kreatif_bisnis'}
    require(all(sum(p.parent.name == k for p in presets) == 10 for k in categories), 'Kategori preset berbeda')
    require(all((package / file).is_file() for file in ('catalog.md', 'preflight.py', 'references/bersama.md')), 'Paket remotion_video tidak lengkap')
    ids = [p.stem for p in presets]
    require(len(ids) == 50 and set(ids) == legacy.keys() - result.keys(), 'ID preset berbeda')
    require((package / 'WAJIBBACA.md').read_bytes() == (package.parent.parent / 'WAJIBBACA.md').read_bytes(), 'WAJIBBACA berbeda')
    return result


def read(path):
    require(not path.is_symlink(), path)
    return json.loads(path.read_text(encoding='utf8')) if path.exists() else {}


def save(path, data):
    with tempfile.NamedTemporaryFile('w', dir=state, delete=False) as f:
        json.dump(data, f, indent=2, sort_keys=True)
        f.flush()
        os.fsync(f.fileno())
    Path(f.name).replace(path)


def current(folder):
    require(not folder.is_symlink(), folder)
    return digest(folder) if folder.exists() else None


def report(status, **details):
    if args.json:
        print(json.dumps(dict(status=status, **details)))
    else:
        print(status)
        for key, value in details.items():
            if value:
                print(f'{key}:', ', '.join(value) if isinstance(value, list) else value)


def transaction(label):
    require(isinstance(label, str) and label.startswith('run-') and Path(label).name == label, 'ID backup salah')
    run = state / label
    require(run.is_dir() and not run.is_symlink(), run)
    for part in ('before', 'after'):
        require((run / part).is_dir() and not (run / part).is_symlink(), run)
    return run


def restore(record):
    run = transaction(record['id'])
    moves = []
    for name, (old, new) in record['changes'].items():
        require(name in legacy or name in added, name)
        target = dest / name
        backup, staged = run / 'before' / name, run / 'after' / name
        actual = current(target), current(backup), current(staged)
        if actual == (old, None, new):
            continue
        require(actual in ((new, old, None), (None, old, new)), f'Konflik rollback: {name}')
        if actual[0]:
            moves.append((target, staged))
        if old:
            moves.append((backup, target))
    save(pending, record)
    for source, target in moves:
        require(not os.path.lexists(target), target)
        source.rename(target)
    if record['previous']:
        save(manifest, record['previous'])
    else:
        manifest.unlink(missing_ok=True)
    pending.unlink()


def run():
    previous = read(manifest)
    require(not pending.is_symlink(), pending)
    if pending.exists():
        require(mode == 'rollback', 'Transaksi terputus. Gunakan --rollback.')
        restore(read(pending))
        return report('OK: transaksi terputus dipulihkan')
    if mode == 'rollback':
        label = previous.get('backup')
        require(label, 'Tidak ada upgrade untuk dipulihkan')
        record = read(transaction(label) / 'record.json')
        require(record['id'] == label, label)
        for name, (_, new) in record['changes'].items():
            require(name in legacy or name in added, name)
            require(current(dest / name) == new, f'Konflik rollback: {name}')
        restore(record)
        return report('OK: rollback', backup=label)

    sources = packages()
    wanted = {n: value for n, (_, value) in sources.items()}
    changes, conflicts = {}, []
    for name in sorted(legacy.keys() | wanted.keys()):
        old, new = current(dest / name), wanted.get(name)
        if old == new:
            continue
        if old and old not in (legacy.get(name), previous.get('skills', {}).get(name)):
            conflicts.append(name)
        changes[name] = (old, new)
    plan = dict(install=[n for n,(a,b) in changes.items() if not a],
                update=[n for n,(a,b) in changes.items() if a and b],
                archive=[n for n,(a,b) in changes.items() if not b], conflicts=conflicts)
    if conflicts or (mode == 'check' and changes) or (mode == 'install' and (plan['update'] or plan['archive'])):
        report('GAGAL: instalasi berbeda. Jangan timpa konflik lokal. Periksa --plan-upgrade.', **plan)
        raise SystemExit(1)
    if mode == 'plan-upgrade':
        return report('Rencana tanpa perubahan skill', **plan)
    ok = f'OK: {len(wanted)} skill terpasang dan valid'
    if mode == 'check':
        return report(ok, skills=sorted(wanted))
    data = dict(skills=wanted, revisions={r: rev for r, rev, _, _ in repos}, backup=previous.get('backup'))
    if not changes:
        if previous != data:
            save(manifest, data)
        return report(ok)
    dest.mkdir(parents=True, exist_ok=True)
    work = Path(tempfile.mkdtemp(prefix='run-', dir=state))
    before, after = work / 'before', work / 'after'
    before.mkdir()
    after.mkdir()
    for name, (_, new) in changes.items():
        if new:
            stage = after / name
            shutil.copytree(sources[name][0], stage, symlinks=True, ignore=shutil.ignore_patterns('.git'))
            require(digest(stage) == new, stage)
            validate(stage, name)
    record = dict(id=work.name, previous=previous, changes=changes)
    if mode == 'upgrade' and (previous or any(a for a,b in changes.values())):
        data['backup'] = work.name
    save(work / 'record.json', record)
    save(pending, record)
    try:
        for name, (old, new) in changes.items():
            target = dest / name
            require(current(target) == old, f'Berubah saat instalasi: {name}')
            if old:
                target.rename(before / name)
            if new:
                require(not os.path.lexists(target), target)
                (after / name).rename(target)
        for name in legacy.keys() | wanted.keys():
            require(current(dest / name) == wanted.get(name), name)
        save(manifest, data)
        pending.unlink()
    except BaseException:
        restore(record)
        raise
    report(ok, backup=data['backup'], **plan)


try:
    require(dest.name not in ('', '.', '..'), 'Tujuan tidak valid')
    require(not any(p.is_symlink() for root in (src, dest, state) for p in (root, *root.parents)), 'Symlink tidak diizinkan')
    require(not any(a.resolve().is_relative_to(b.resolve()) for a,b in ((src,dest),(dest,src),(src,state),(state,src))), 'Folder bertumpuk')
    state.mkdir(parents=True, exist_ok=True)
    lock = state / 'installer.lock'
    require(not lock.is_symlink(), lock)
    with lock.open('a+b') as handle:
        if os.name == 'nt':
            import msvcrt
            msvcrt.locking(handle.fileno(), msvcrt.LK_NBLCK, 1)
        else:
            import fcntl
            fcntl.flock(handle, fcntl.LOCK_EX | fcntl.LOCK_NB)
        run()
except (OSError, ValueError, KeyError, TypeError, AttributeError, subprocess.SubprocessError, yaml.YAMLError) as exc:
    report('GAGAL', error=str(exc))
    sys.exit(1)
PY
