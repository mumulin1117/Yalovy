#!/usr/bin/env python3
import copy
import hashlib
import json
import os
import platform
import secrets
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

sys.dont_write_bytecode = True
from profile import validate

KIT = Path(__file__).resolve().parents[1]


def require(condition, message):
    if not condition:
        raise AssertionError(message)


def main():
    require(shutil.which('node'), 'Node.js is required for H5 syntax checks')
    for required in ('python3', 'xcrun'):
        require(shutil.which(required), 'Missing tool: ' + required)
    reference = json.loads((KIT/'config/yalovy.reference.json').read_text())
    config = copy.deepcopy(reference)
    config['referenceOnly'] = False
    config['brand'].update({'name': 'Orchard Companion', 'primary': '#3C7C62', 'background': '#FAF8F1', 'text': '#14251C', 'accent': '#DBA35A', 'loadingAccent': '#3C7C62', 'secondaryAccent': '#DBA35A', 'launchBackgroundPath': str(KIT/'H5/reference/RegistrationWelcome/AboutYalo/launch-background.png')})
    config['registration'].update({'baseURL': 'https://registration.example.invalid', 'appID': '98765432'})
    config['business'].update({'baseURL': 'https://business.example.invalid', 'readyPath': '/orchard/ready', 'verifyPath': '/orchard/verify', 'background': '#FAF8F1', 'text': '#14251C'})
    for group in ('requestFields', 'receive', 'callback'):
        for key in config['business'][group]:
            config['business'][group][key] = 'orchard_' + group + '_' + key
    config['resources'].update({'archiveName': 'registrationBundle', 'cacheDirectory': 'orchardRegistration', 'archiveKeyHex': secrets.token_hex(32), 'aArchiveName': 'orchardArchive', 'aCacheDirectory': 'orchardContents', 'aRequiredFiles': ['orchard.html', 'assets/orchard.js'], 'aEntryFile': 'orchard.html', 'legacyWelcomeScriptPattern': ''})
    for key in config['persistence']:
        config['persistence'][key] = config['persistence'][key].replace('Yalovy', 'Orchard').replace('yalovy', 'orchard')
    config['aSession'].update({'accountStorageKey': 'orchard.account.v1', 'seedAccountEmail': '', 'defaultDisplayName': 'Member "One" \\ Guest', 'anonymousUsernamePrefix': 'orchard_', 'defaultAvatarURL': './orchard-avatar.png', 'registeredInitialTokens': 0})
    config['pages'].update({'welcomeTitle': 'Keep your everyday discoveries', 'welcomeSubtitle': 'Stories that grow with you.', 'communityTitle': 'Care for your community', 'communitySubtitle': 'A little kindness makes room for everyone.', 'communityRules': [{'title': 'Be kind', 'body': 'Treat others with respect.'}, {'title': 'Share responsibly', 'body': 'Publish content you have permission to share.'}]})
    validate(config, pack=True)
    negatives = [
        ('persistence.purchaseRecordsKey', '../outside'),
        ('registration.baseURL', 'https://example.invalid:invalid'),
        ('business.baseURL', 'https://example.invalid:8443'),
        ('resources.cacheDirectory', config['resources']['aCacheDirectory']),
        ('resources.cacheDirectory', config['resources']['aCacheDirectory'] + '/child'),
        ('resources.archiveName', config['resources']['aArchiveName']),
        ('resources.archiveKeyHex', ''),
        ('business.verificationSuccessContract', 'assume-success'),
        ('business.receive.productID', config['business']['receive']['orderID']),
        ('registration.paths.open', '/old/open'),
        ('referenceOnly', True),
    ]
    for dotted, value in negatives:
        broken = copy.deepcopy(config)
        parts = dotted.split('.')
        cursor = broken
        for key in parts[:-1]:
            cursor = cursor[key]
        cursor[parts[-1]] = value
        try:
            validate(broken, pack=True)
        except ValueError:
            pass
        else:
            raise AssertionError('Accepted invalid configuration: ' + dotted)
    subprocess.run([sys.executable, str(KIT/'H5/checks/check_h5.py')], check=True)
    with tempfile.TemporaryDirectory(prefix='migration-kit-checks-') as folder:
        work = Path(folder)
        config_path = work/'profile.json'
        config_path.write_text(json.dumps(config, ensure_ascii=False, indent=2))
        dist = work/'input-dist'
        shutil.copytree(KIT/'H5/reference/RegistrationWelcome', dist)
        (dist/'runtime-manifest.json').write_text('{"test":"must be retained"}')
        (dist/'readme.md').write_text('A runtime can request any extension; this file must be retained.')
        (dist/'.well-known').mkdir()
        (dist/'.well-known/runtime.json').write_text('{"retained":true}')
        before = {str(f.relative_to(dist)): hashlib.sha256(f.read_bytes()).hexdigest() for f in dist.rglob('*') if f.is_file()}
        output = work/'generated'
        command = [sys.executable, str(KIT/'scripts/create_project.py'), '--config', str(config_path), '--dist', str(dist), '--output', str(output)]
        subprocess.run(command + ['--validate-only'], check=True)
        require(not output.exists(), 'Validation created output')
        subprocess.run(command, check=True)
        manifest = json.loads((output/'generation-manifest.json').read_text())
        require(manifest['archiveRoundTripVerified'], 'Missing archive round-trip proof')
        for relative, expected in manifest['generatedFiles'].items():
            require(hashlib.sha256((output/relative).read_bytes()).hexdigest() == expected, 'Generated file checksum mismatch')
        native = output/'yalovyui'
        require('GrowthJournalPigMastication.memoryKeepsake' not in '\n'.join(p.read_text() for p in native.glob('*.swift')), 'String transformation dependency retained')
        require('return "fiu' not in (native/'PetAlmanac.swift').read_text(), 'Fixed device ID was copied')
        require('https://yalovymuse.online' not in (native/'AnniversaryMemoir.swift').read_text(), 'Reference registration host leaked')
        require('https://yalo.zuid600r.link' not in (native/'AnniversaryMemoir.swift').read_text(), 'Reference B host leaked')
        require('UIColor(red: 250 / 255, green: 248 / 255, blue: 241 / 255, alpha: 1)' in (native/'YalovysiameseLigninController.swift').read_text(), 'Native background did not follow brand')
        require('orchard_receive_actionField' in (native/'AnniversaryMemoir.swift').read_text(), 'Different B contract was not generated')
        sdk = subprocess.check_output(['xcrun', '--sdk', 'iphonesimulator', '--show-sdk-path'], text=True).strip()
        architecture = 'arm64' if platform.machine() == 'arm64' else 'x86_64'
        subprocess.run(['xcrun', '--sdk', 'iphonesimulator', 'swiftc', '-typecheck', '-swift-version', '5', '-sdk', sdk, '-target', architecture + '-apple-ios15.6-simulator', *map(str, sorted(native.glob('*.swift')))], check=True)
        for optimization, label in (('-Onone', 'Debug'), ('-O', 'Release')):
            subprocess.run(['xcrun', '--sdk', 'iphonesimulator', 'swiftc', '-emit-library', '-swift-version', '5', '-module-name', 'MigrationIntegration', '-sdk', sdk, '-target', architecture + '-apple-ios15.6-simulator', optimization, *map(str, sorted(native.glob('*.swift'))), '-o', str(work/('Integration-'+label+'.dylib'))], check=True)
        if os.environ.get('PLAYWRIGHT_MODULE'):
            subprocess.run(['node', str(KIT/'H5/checks/PagesChecks.cjs'), str(native/'RegistrationWelcome'), config['brand']['name']], check=True)
        else:
            print('Browser rendering checks skipped; set PLAYWRIGHT_MODULE to an installed Playwright package to include WebKit.')
        result = subprocess.run(command, capture_output=True, text=True)
        require(result.returncode != 0 and 'existing app files are never overwritten' in result.stderr, 'Existing output could be overwritten')
        after = {str(f.relative_to(dist)): hashlib.sha256(f.read_bytes()).hexdigest() for f in dist.rglob('*') if f.is_file()}
        require(before == after, 'Input dist was modified')
    print('Migration kit checks passed: distinct-project generation, rejected configurations, unchanged dist, native Debug/Release library compilation, archive byte round trip, overwrite protection.')


if __name__ == '__main__':
    main()
