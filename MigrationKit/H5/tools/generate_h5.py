#!/usr/bin/env python3
"""Stage a compatible registration dist; never rewrite its compiled business module."""
import argparse
import hashlib
import html
import json
import re
import shutil
import sys
from pathlib import Path
from urllib.parse import urlsplit

KIT = Path(__file__).resolve().parents[1]
PATHS = {
    'open': '/client/face-verification/open',
    'userStatus': '/client/face-verification/user-status',
    'session': '/client/face-verification/session',
    'result': '/client/face-verification/result',
    'decline': '/client/face-verification/decline',
}
SESSION_KEYS = ('accountStorageKey', 'homePath', 'appRootID', 'piniaStoreID',
                'seedAccountEmail', 'defaultDisplayName', 'anonymousUsernamePrefix',
                'defaultAvatarURL', 'registeredInitialTokens', 'anonymousInitialTokens')


def sha(data):
    return hashlib.sha256(data).hexdigest()


def scripts(source):
    return [sha(match.group(2).encode('utf-8'))
            for match in re.finditer(r'<script\b([^>]*)>([\s\S]*?)</script\s*>', source, re.I)
            if re.search(r'\btype\s*=\s*[\"\x27]module[\"\x27]', match.group(1), re.I)]


def text_literal(source, name):
    match = re.search(r'\b' + re.escape(name) + r'''\s*:\s*(['"])([^'"\r\n]+)\1''', source)
    if not match:
        raise ValueError(f'config/face-config.js 缺少明文 {name}；需要适配实际协议，不能猜测。')
    return match.group(2), match.span(2)


def source_file(profile_dir, value, name):
    path = Path(value).expanduser()
    if not path.is_absolute():
        path = profile_dir / path
    if not path.is_file() or path.is_symlink():
        raise ValueError(f'{name} 必须指向存在的普通文件：{path}')
    return path.resolve()


def check(config, dist):
    if not dist.is_dir() or dist.is_symlink():
        raise ValueError('dist 必须是现有普通目录。')
    for item in dist.rglob('*'):
        if item.is_symlink():
            raise ValueError(f'dist 不允许符号链接：{item}')
        if any(part in ('.git', 'node_modules') for part in item.relative_to(dist).parts):
            raise ValueError(f'输入应为编译产物，不能包含 .git 或 node_modules：{item}')
    index = (dist / 'index.html').read_text(encoding='utf-8')
    face = (dist / 'config/face-config.js').read_text(encoding='utf-8')
    for name, value in PATHS.items():
        if text_literal(face, name + 'Path')[0] != value:
            raise ValueError(f'dist 的 {name} 路径不兼容当前 v2；请适配新协议后再迁移。')
    supplied_paths = config.get('registration', {}).get('paths', {})
    for name, value in supplied_paths.items():
        plain = name[:-4] if name.endswith('Path') else name
        if plain not in PATHS or PATHS[plain] != value:
            raise ValueError(f'registration.paths.{name} 与已验证 v2 协议不同。')
    base = config['registration']['baseURL']
    url = urlsplit(base)
    try:
        port = url.port
    except ValueError as error:
        raise ValueError('registration.baseURL 端口无效。') from error
    if url.scheme != 'https' or not url.hostname or url.username or url.password or url.query or url.fragment or url.path not in ('', '/') or port not in (None, 443) or re.search(r'''[\s'"<>\\]''', base):
        raise ValueError('registration.baseURL 必须是无路径、Query、凭据的 HTTPS origin。')
    if not re.search(r'<script\b[^>]*src=[\"\x27](?:\./)?config/face-config\.js[\"\x27]', index, re.I):
        raise ValueError('index.html 未找到独立 face-config 引用，无法安全注入。')
    js_sources = index + ''.join(p.read_text(encoding='utf-8') for p in (dist/'assets').rglob('*.js') if p.name != 'face-runtime.js')
    for marker in ('openUrl', '__REGISTRATION_FACE_CONFIG__'):
        if marker not in js_sources and marker not in face:
            raise ValueError(f'dist 缺少兼容标识 {marker}；不自动修改未知业务脚本。')
    brand = config['brand']
    if not isinstance(brand.get('name'), str) or not brand['name'].strip():
        raise ValueError('brand.name 必填。')
    for key in ('primary', 'background', 'text', 'accent'):
        if not re.fullmatch(r'#[a-fA-F0-9]{6}', brand.get(key, '')):
            raise ValueError(f'brand.{key} 必须是 #RRGGBB。')
    for key in ('loadingAccent', 'secondaryAccent'):
        if brand.get(key) and not re.fullmatch(r'#[a-fA-F0-9]{6}', brand[key]):
            raise ValueError(f'brand.{key} 必须是 #RRGGBB。')
    session = config['aSession']
    for key in SESSION_KEYS:
        if key not in session:
            raise ValueError(f'aSession.{key} 未配置。A store 适配不能自动推断。')
    for key in ('registeredInitialTokens', 'anonymousInitialTokens'):
        if not isinstance(session[key], (int, float)) or isinstance(session[key], bool):
            raise ValueError(f'aSession.{key} 必须是数字。')
    for key in SESSION_KEYS[:-2]:
        if not isinstance(session[key], str):
            raise ValueError(f'aSession.{key} 必须是字符串。')
    return index, face


def generate(config_path, dist_path, output=None, validate_only=False):
    config_path = Path(config_path).resolve()
    raw_dist = Path(dist_path).expanduser().absolute()
    if raw_dist.is_symlink():
        raise ValueError('dist 不允许符号链接。')
    dist = raw_dist.resolve()
    config = json.loads(config_path.read_text(encoding='utf-8'))
    index, face = check(config, dist)
    brand = config['brand']
    assets = {}
    for key in ('logoPath', 'launchBackgroundPath', 'heroPath', 'themeCSSPath', 'petRunnerScriptPath', 'loadingScriptPath'):
        if brand.get(key):
            assets[key] = source_file(config_path.parent, brand[key], 'brand.' + key)
    if 'launchBackgroundPath' in assets and assets['launchBackgroundPath'].read_bytes()[:8] != b'\x89PNG\r\n\x1a\n':
        raise ValueError('brand.launchBackgroundPath 必须是 PNG。')
    pages = config.get('pages', {})
    rules = pages.get('communityRules', [])
    if not isinstance(rules, list) or any(not isinstance(rule, dict) or not isinstance(rule.get('title'), str) or not isinstance(rule.get('body'), str) for rule in rules):
        raise ValueError('pages.communityRules 必须是 title/body 明文对象列表。')
    for key in ('welcomeTitle', 'welcomeSubtitle', 'continueLabel', 'communityTitle', 'communitySubtitle', 'acknowledgeLabel'):
        if key in pages and not isinstance(pages[key], str):
            raise ValueError(f'pages.{key} 必须是字符串。')
    report = {
        'protocol': 2, 'paths': PATHS, 'compiledModulesBefore': scripts(index),
        'manualGates': ['A store 字段/方法/账号/退出删除适配必须完成', '目标 dist 内的品牌名称、法律文本须由 H5 源码构建交付', '欢迎页与社区规则按目标主题做视觉和内容审核', '真机相机、购买与后台验单待联调'],
        'pagesNeedsReview': not bool(rules and pages.get('welcomeTitle') and pages.get('communityTitle')),
        'visualReviewRequired': True,
        'warnings': [],
    }
    if not (assets.get('launchBackgroundPath')):
        report['warnings'].append('未提供目标启动图，保留参考启动图；发布前必须替换并与原生启动图一致。')
    if brand['name'] != 'Yalovy' and 'Yalovy' in index:
        report['warnings'].append('输入 dist 含 Yalovy 文案；外部品牌覆盖不能改写编译业务模块，请向 H5 方取得目标品牌重新构建包。')
    if not assets.get('themeCSSPath'):
        report['warnings'].append('未提供目标 dist 选择器覆盖，仅生成通用配色；图标着色和布局须审核。')
    if validate_only:
        return report
    raw_output = Path(output).expanduser().absolute()
    if raw_output.is_symlink():
        raise ValueError('输出目录不允许符号链接。')
    output = raw_output.resolve()
    if output.exists() or output.is_symlink():
        raise ValueError(f'输出目录必须不存在，避免覆盖已有 App/dist：{output}')
    if output == dist or dist in output.parents or output in dist.parents:
        raise ValueError('输出目录与输入 dist 不能互相嵌套。')
    kit_root = KIT.parent
    if output == kit_root or kit_root in output.parents or output in kit_root.parents:
        raise ValueError('输出目录与迁移包不能互相嵌套。')
    shutil.copytree(dist, output)
    about = output/'AboutYalo'
    shutil.copytree(KIT/'overlay/AboutYalo', about, dirs_exist_ok=True)
    shutil.copytree(KIT/'templates/AboutYalo', about, dirs_exist_ok=True)
    asset_dir = about/'project-assets'
    asset_dir.mkdir(exist_ok=True)
    urls = {}
    for key in ('logoPath', 'heroPath'):
        if key in assets:
            stem = 'logo' if key == 'logoPath' else 'hero'
            dest = asset_dir/(stem + assets[key].suffix.lower())
            shutil.copyfile(assets[key], dest)
            urls[stem+'URL'] = './project-assets/'+dest.name
    if 'launchBackgroundPath' in assets:
        shutil.copyfile(assets['launchBackgroundPath'], about/'launch-background.png')
    if 'themeCSSPath' in assets:
        shutil.copyfile(assets['themeCSSPath'], about/'project-dist.css')
    else:
        (about/'project-dist.css').write_text('', encoding='utf-8')
    for key, filename in [('petRunnerScriptPath', 'pet-runner.js'), ('loadingScriptPath', 'loading.js')]:
        if key in assets:
            shutil.copyfile(assets[key], about/filename)
        else:
            p = about/filename
            visual = p.read_text(encoding='utf-8').replace("'#c7f53d'", json.dumps(brand.get('loadingAccent') or brand['primary'])).replace("'#d6fa78'", json.dumps(brand.get('secondaryAccent') or brand['accent']))
            p.write_text(visual, encoding='utf-8')
    # JSON literals stay readable. Script-closing characters are escaped for safe embedding.
    brand_data = {key: brand[key] for key in ('name', 'primary', 'background', 'text', 'accent')}
    brand_data.update(urls)
    brand_data['pages'] = pages
    encoded = json.dumps(brand_data, ensure_ascii=False, indent=2).replace('<', '\\u003c')
    (about/'project-brand.js').write_text('window.YalovyBrand = Object.freeze(' + encoded + ');\n', encoding='utf-8')
    journal = {key: config['aSession'][key] for key in SESSION_KEYS}
    (about/'yalovy-project.js').write_text('window.YalovyProject = Object.freeze({journal: Object.freeze(' + json.dumps(journal, ensure_ascii=False, indent=2).replace('<', '\\u003c') + ')});\n', encoding='utf-8')
    tokens = {
        'primary': brand['primary'], 'background': brand['background'], 'text': brand['text'],
        'accent': brand['accent'], 'on-primary': '#151515', 'muted': brand['text'] + 'B3',
        'surface': brand['background'], 'border': brand['text'] + '33',
    }
    r, g, b = (int(brand['primary'][i:i+2], 16) for i in (1, 3, 5))
    tokens['on-primary'] = '#151515' if (.299*r + .587*g + .114*b) > 150 else '#FFFFFF'
    css = ':root{\n' + ''.join('  --project-'+key+': '+value+';\n' for key, value in tokens.items()) + '}\n'
    if urls.get('logoURL'):
        css += '.welcome__logo{content:url(' + json.dumps(urls['logoURL']) + ');object-fit:contain}\n'
    (about/'project-tokens.css').write_text(css, encoding='utf-8')
    title = html.escape(brand['name'])
    for name in ('bootstrap.html', 'status.html'):
        text = (about/name).read_text(encoding='utf-8')
        text = text.replace('<html lang="en">', '<html lang="en" class="project-status">')
        text = re.sub(r'<title>[^<]*</title>', lambda _: '<title>'+title+'</title>', text)
        text = text.replace('aria-label="Opening Yalovy"', 'aria-label="'+html.escape('Opening '+brand['name'], quote=True)+'"')
        text = text.replace('</head>', '<link rel="stylesheet" href="./project-tokens.css">\n<link rel="stylesheet" href="./project-theme.css">\n<script src="./project-brand.js"></script>\n</head>')
        (about/name).write_text(text, encoding='utf-8')
    # Insert only external adapter tags. Inline business module remains byte-identical.
    required = ['project-brand.js', 'yalovy-api.js', 'yalovy-native.js']
    missing = [name for name in required if not re.search(r'src=[\"\x27](?:\./)?AboutYalo/'+re.escape(name)+r'[\"\x27]', index)]
    anchor = re.search(r'<script\b[^>]*src=[\"\x27](?:\./)?config/face-config\.js[\"\x27][^>]*>\s*</script\s*>', index, re.I)
    if anchor is None:
        raise ValueError('face-config script 标签格式不兼容，不能安全注入。')
    additions = ''.join('\n<script src="./AboutYalo/'+name+'"></script>' for name in missing)
    index = index[:anchor.end()] + additions + index[anchor.end():]
    links = ''.join('\n<link rel="stylesheet" href="./AboutYalo/'+name+'">'
                    for name in ('project-tokens.css', 'project-theme.css', 'project-dist.css')
                    if not re.search(r'href=[\"\x27](?:\./)?AboutYalo/'+re.escape(name)+r'[\"\x27]', index))
    index = re.sub(r'</head\s*>', links+'\n</head>', index, count=1, flags=re.I)
    (output/'index.html').write_text(index, encoding='utf-8')
    _, span = text_literal(face, 'baseUrl')
    face = face[:span[0]] + config['registration']['baseURL'].rstrip('/') + face[span[1]:]
    (output/'config/face-config.js').write_text(face, encoding='utf-8')
    report['compiledModulesAfter'] = scripts(index)
    if report['compiledModulesBefore'] != report['compiledModulesAfter']:
        raise ValueError('编译模块字节变化，拒绝此生成结果。')
    retained = {}
    for source in dist.rglob('*'):
        if source.is_file() and source.relative_to(dist).parts[0] != 'AboutYalo' and source.relative_to(dist).as_posix() not in ('index.html', 'config/face-config.js'):
            target = output/source.relative_to(dist)
            if source.read_bytes() != target.read_bytes():
                raise ValueError(f'输入业务资产字节变化：{source.relative_to(dist)}')
            retained[source.relative_to(dist).as_posix()] = sha(source.read_bytes())
    report['preservedFiles'] = retained
    report['files'] = {f.relative_to(output).as_posix(): sha(f.read_bytes()) for f in sorted(output.rglob('*')) if f.is_file()}
    (output/'migration-h5-report.json').write_text(json.dumps(report, ensure_ascii=False, indent=2)+'\n', encoding='utf-8')
    return report


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--config', required=True)
    parser.add_argument('--dist', required=True)
    parser.add_argument('--output')
    parser.add_argument('--validate-only', action='store_true')
    args = parser.parse_args()
    if not args.validate_only and not args.output:
        parser.error('生成时需要 --output NEW_DIRECTORY。')
    try:
        report = generate(args.config, args.dist, args.output, args.validate_only)
    except (ValueError, KeyError, OSError, json.JSONDecodeError) as error:
        parser.exit(1, str(error)+'\n')
    print(json.dumps({'valid': True, 'protocol': report['protocol'], 'pagesNeedsReview': report['pagesNeedsReview'], 'warnings': report['warnings']}, ensure_ascii=False))


if __name__ == '__main__':
    main()
