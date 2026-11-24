#!/usr/bin/env python3
"""Offline staging and preservation checks; no backend, identity, camera or purchases."""
import copy
import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.dont_write_bytecode = True
spec = importlib.util.spec_from_file_location('generate_h5', ROOT/'tools/generate_h5.py')
module = importlib.util.module_from_spec(spec)
spec.loader.exec_module(module)


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def main():
    source = ROOT/'reference/RegistrationWelcome'
    baseline = {p.relative_to(source).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in source.rglob('*') if p.is_file()}
    config = {
        'registration': {'baseURL': 'https://example.com', 'paths': module.PATHS},
        'brand': {'name': 'NewBrand', 'primary': '#2F78C4', 'background': '#10151A', 'text': '#FFFFFF', 'accent': '#F2C365', 'launchBackgroundPath': str(source/'AboutYalo/launch-background.png')},
        'aSession': {'accountStorageKey': 'newbrand.account.v1', 'homePath': '/pages/home/index', 'appRootID': 'app', 'piniaStoreID': 'target-store', 'seedAccountEmail': '', 'defaultDisplayName': 'Member', 'anonymousUsernamePrefix': 'member_', 'defaultAvatarURL': './avatar.png', 'registeredInitialTokens': 0, 'anonymousInitialTokens': 0},
        'pages': {'welcomeTitle': 'Hello </script>', 'communityTitle': 'Share thoughtfully', 'communityRules': [{'title': 'Kindness', 'body': 'Respect one another.'}]},
    }
    with tempfile.TemporaryDirectory(prefix='migration-h5-checks-') as temp:
        temp = Path(temp)
        profile = temp/'profile.json'
        profile.write_text(json.dumps(config), encoding='utf-8')
        module.generate(profile, source, validate_only=True)
        require(not (temp/'output').exists(), 'validation unexpectedly created output')
        report = module.generate(profile, source, temp/'output')
        require(report['compiledModulesBefore'] == report['compiledModulesAfter'], 'compiled module changed')
        require(report['preservedFiles'], 'missing preserved-file proof')
        require(report['manualGates'] and report['visualReviewRequired'], 'manual acceptance gates lost')
        index = (temp/'output/index.html').read_text()
        for name in ('yalovy-api.js', 'yalovy-native.js', 'project-brand.js'):
            require(len(re.findall(r'src="./AboutYalo/'+re.escape(name)+'"', index)) == 1, 'duplicate or missing script: '+name)
        require('<script>' not in (temp/'output/AboutYalo/project-brand.js').read_text(), 'unsafe script content')
        require('Hello \\u003c/script>' in (temp/'output/AboutYalo/project-brand.js').read_text(), 'HTML delimiter not escaped')
        for filename in ('yalovy-api.js', 'yalovy-native.js', 'yalovy-journal-session.js', 'bootstrap.js', 'status.js'):
            require((ROOT/'overlay/AboutYalo'/filename).read_bytes() == (temp/'output/AboutYalo'/filename).read_bytes(), 'business adapter changed: '+filename)
        for field, value in [('baseURL', 'http://example.com'), ('baseURL', 'https://example.com/path'), ('baseURL', 'https://example.com:8443'), ('baseURL', 'https://example.com:invalid'), ('baseURL', "https://example.com'bad")]:
            broken = copy.deepcopy(config)
            broken['registration'][field] = value
            profile.write_text(json.dumps(broken))
            try:
                module.generate(profile, source, validate_only=True)
            except ValueError:
                pass
            else:
                raise AssertionError('invalid origin accepted')
        broken = copy.deepcopy(config)
        broken['registration']['paths'] = {'open': '/unknown/open'}
        profile.write_text(json.dumps(broken))
        try:
            module.generate(profile, source, validate_only=True)
        except ValueError:
            pass
        else:
            raise AssertionError('unknown API contract accepted')
        profile.write_text(json.dumps(config))
        linked = temp/'linked-dist'
        linked.symlink_to(source, target_is_directory=True)
        try:
            module.generate(profile, linked, validate_only=True)
        except ValueError:
            pass
        else:
            raise AssertionError('symlink input accepted')
        injected = temp/'invalid-dist'
        shutil.copytree(source, injected)
        (injected/'node_modules').mkdir()
        try:
            module.generate(profile, injected, validate_only=True)
        except ValueError:
            pass
        else:
            raise AssertionError('node_modules accepted in compiled input')
        try:
            module.generate(profile, source, ROOT/'must-not-exist')
        except ValueError:
            pass
        else:
            raise AssertionError('output inside kit accepted')
        try:
            module.generate(profile, source, temp/'output')
        except ValueError:
            pass
        else:
            raise AssertionError('existing output overwritten')
        node = shutil.which('node')
        if node:
            for file in (temp/'output/AboutYalo').glob('*.js'):
                subprocess.run([node, '--check', str(file)], check=True, capture_output=True)
    after = {p.relative_to(source).as_posix(): hashlib.sha256(p.read_bytes()).hexdigest() for p in source.rglob('*') if p.is_file()}
    require(baseline == after, 'source reference modified')
    for relative, item in json.loads((ROOT/'reference-manifest.json').read_text()).items():
        require(hashlib.sha256((ROOT/relative).read_bytes()).hexdigest() == item['sha256'], 'reference checksum mismatch: '+relative)
    print('H5 offline staging, preservation, safe configuration and syntax checks passed.')


if __name__ == '__main__':
    main()
