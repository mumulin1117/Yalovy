#!/usr/bin/env python3
import argparse
import hashlib
import json
import re
import shutil
import subprocess
import tempfile
from pathlib import Path

from profile import at, load, render_environment, swift_string, validate

KIT = Path(__file__).resolve().parents[1]


def substitute(source, old, new, count=1):
    if source.count(old) != count:
        raise ValueError('Unexpected reference shape: ' + old[:80])
    return source.replace(old, new)


def color(value, alpha=1):
    components = [int(value[i:i + 2], 16) for i in (1, 3, 5)]
    return 'UIColor(red: ' + str(components[0]) + ' / 255, green: ' + str(components[1]) + ' / 255, blue: ' + str(components[2]) + ' / 255, alpha: ' + str(alpha) + ')'


def write_native(profile, destination):
    reference = KIT / 'Native/reference'
    for file in reference.glob('*.swift'):
        shutil.copy2(file, destination / file.name)
    (destination / 'AnniversaryMemoir.swift').write_text(render_environment(profile, reference / 'AnniversaryMemoir.swift'))
    file = destination / 'SeasonalKeepsake.swift'
    file.write_text(substitute(file.read_text(), 'appendingPathComponent("YalovyPurchases",', 'appendingPathComponent(' + swift_string(at(profile, 'persistence.purchasesDirectory')) + ','))
    file = destination / 'YalovymerlinAssimilationController.swift'
    source = substitute(file.read_text(), 'dragonZincRug: "registrationPortrait", viscachaOlfactoryLettuce: "registrationWelcome",',
                        'dragonZincRug: ' + swift_string(at(profile, 'resources.archiveName')) + ', viscachaOlfactoryLettuce: ' + swift_string(at(profile, 'resources.cacheDirectory')) + ',')
    file.write_text(source)
    for name in ('YalovysiameseLigninController.swift', 'YalovymerlinAssimilationController.swift'):
        file = destination / name
        file.write_text(substitute(file.read_text(), 'UIColor(red: 0.082, green: 0.09, blue: 0.082, alpha: 1)', color(at(profile, 'brand.background'))))
    file = destination / 'SunshineOuting.swift'
    source = substitute(file.read_text(), 'UIColor(red: 4 / 255, green: 3 / 255, blue: 19 / 255, alpha: 1)', color(at(profile, 'business.background')))
    source = substitute(source, 'UIColor(red: 0.082, green: 0.09, blue: 0.082, alpha: 1)', color(at(profile, 'business.background')))
    source = substitute(source, 'UIColor(red: 0.78, green: 0.96, blue: 0.24, alpha: 1)', color(at(profile, 'brand.primary')))
    primary = [int(at(profile, 'brand.primary')[i:i+2], 16) for i in (1, 3, 5)]
    foreground = '#151515' if sum(c * w for c, w in zip(primary, (.299, .587, .114))) > 150 else '#FFFFFF'
    source = substitute(source, 'UIColor(red: 0, green: 0, blue: 0, alpha: 1)', color(foreground))
    source = source.replace('color = .white', 'color = ' + color(at(profile, 'business.text'))).replace('textColor = .white', 'textColor = ' + color(at(profile, 'business.text')))
    file.write_text(source)
    file = destination / 'BirthdayKeepsake.swift'
    source = substitute(file.read_text(), 'UIColor(red: 4 / 255, green: 3 / 255, blue: 19 / 255, alpha: 1)', color(at(profile, 'business.background')))
    source = substitute(source, 'UIColor(red: 0.08, green: 0.055, blue: 0.16, alpha: 0.97)', color(at(profile, 'business.background'), 0.97))
    source = substitute(source, 'UIColor(red: 0.11, green: 0.07, blue: 0.22, alpha: 0.05)', color(at(profile, 'business.background'), 0.05))
    source = substitute(source, 'carpusNocturnalLucerne.textColor = .white', 'carpusNocturnalLucerne.textColor = ' + color(at(profile, 'business.text')))
    source = substitute(source, 'UIColor(white: 1, alpha: 0.76)', color(at(profile, 'business.text'), 0.76))
    file.write_text(source)
    file = destination / 'CoatPortrait.swift'
    source = substitute(file.read_text(), 'appendingPathComponent("yalovy-pet-shell.html")', 'appendingPathComponent(' + swift_string(at(profile, 'resources.aEntryFile')) + ')')
    original = next(line for line in source.splitlines() if 'let napeIronPhosphorescence = #' in line)
    source = substitute(source, original, '        let napeIronPhosphorescence = ' + swift_string(at(profile, 'resources.legacyWelcomeScriptPattern')))
    source = substitute(source, 'let akitaRejuvenationAgile = coonhoundSootheDandelion.replacingOccurrences(of: napeIronPhosphorescence, with: "", options: .regularExpression)',
                        'let akitaRejuvenationAgile = napeIronPhosphorescence.isEmpty ? coonhoundSootheDandelion : coonhoundSootheDandelion.replacingOccurrences(of: napeIronPhosphorescence, with: "", options: .regularExpression)')
    file.write_text(source)
    file = destination / 'YearlyGrowthMosaic.swift'
    source = file.read_text()
    source = substitute(source, 'dragonZincRug: String = "growthPortrait", viscachaOlfactoryLettuce: String = "yearlyGrowthMosaic",',
                        'dragonZincRug: String = ' + swift_string(at(profile, 'resources.aArchiveName')) + ', viscachaOlfactoryLettuce: String = ' + swift_string(at(profile, 'resources.aCacheDirectory')) + ',')
    source = substitute(source, '["yalovy-pet-shell.html", "yalovycheukids/yalovy-pet-journal-core.js"]', '[' + ', '.join(swift_string(x) for x in at(profile, 'resources.aRequiredFiles')) + ']')
    key = bytes.fromhex(at(profile, 'resources.archiveKeyHex'))
    source, count = re.subn(r'static let memoryRetention = SymmetricKey\(data: Data\(\[[^\]]+\]\)\)',
                          'static let memoryRetention = SymmetricKey(data: Data([' + ', '.join(str(x) for x in key) + ']))', source)
    if count != 1:
        raise ValueError('Unexpected archive key declaration')
    file.write_text(source)
    if any('GrowthJournalPigMastication.memoryKeepsake' in f.read_text() for f in destination.glob('*.swift')):
        raise ValueError('Transformed string dependency must not be shipped')


def main():
    parser = argparse.ArgumentParser(description='Generate a separate, reviewable integration staging folder; never edits a target app.')
    parser.add_argument('--config', type=Path, required=True)
    parser.add_argument('--dist', type=Path, required=True)
    parser.add_argument('--output', type=Path, required=True)
    parser.add_argument('--validate-only', action='store_true')
    args = parser.parse_args()
    profile = validate(load(args.config), pack=True)
    if args.dist.is_symlink() or args.output.is_symlink():
        raise ValueError('Input and output directory paths must not be symbolic links')
    output = args.output.resolve()
    if output.exists():
        raise ValueError('Output must be a new directory; existing app files are never overwritten')
    dist = args.dist.resolve()
    if not dist.is_dir():
        raise ValueError('dist directory does not exist')
    if dist == output or dist in output.parents or output in dist.parents or KIT == output or KIT in output.parents or output in KIT.parents:
        raise ValueError('Output must be separate from the input dist and MigrationKit')
    h5_command = ['python3', str(KIT / 'H5/tools/generate_h5.py'), '--config', str(args.config.resolve()), '--dist', str(dist)]
    if args.validate_only:
        subprocess.run(h5_command + ['--output', str(output / 'yalovyui/RegistrationWelcome'), '--validate-only'], check=True)
        print('Configuration and dist are compatible. A-session adaptation and brand design still require review.')
        return
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='.migration-stage-', dir=output.parent) as folder:
        stage = Path(folder)
        native = stage / 'yalovyui'
        native.mkdir()
        write_native(profile, native)
        subprocess.run(h5_command + ['--output', str(native / 'RegistrationWelcome')], check=True)
        (stage / 'project.profile.json').write_text(json.dumps(profile, ensure_ascii=False, indent=2) + '\n')
        with tempfile.TemporaryDirectory(prefix='migration-tools-') as tools:
            executable = Path(tools) / 'PackResources'
            subprocess.run(['xcrun', 'swiftc', '-parse-as-library', str(KIT / 'scripts/PackResources.swift'), '-o', str(executable)], check=True)
            subprocess.run([str(executable), str(native / 'RegistrationWelcome'), str(native / (at(profile, 'resources.archiveName') + '.png')), str(stage / 'project.profile.json')], check=True)
            verifier = Path(tools) / 'VerifyArchive'
            subprocess.run(['xcrun', 'swiftc', '-parse-as-library', str(native / 'YearlyGrowthMosaic.swift'), str(KIT / 'scripts/VerifyArchive.swift'), '-o', str(verifier)], check=True)
            subprocess.run([str(verifier), str(native / 'RegistrationWelcome'), str(native / (at(profile, 'resources.archiveName') + '.png'))], check=True)
        shutil.copytree(KIT / 'Native/adapters', stage / 'integration-fragments')
        (stage / 'integration-fragments/Scene.fragment.txt').write_text('''window.backgroundColor = ''' + color(at(profile, 'brand.background')) + '''
CoatPortrait.clawFermentSpelt.pupEnrichmentGleam(kestrelSeleniumEnclosureBolster: window) {
    YourExistingSignedInRootController()
}
window.makeKeyAndVisible()
''')
        shutil.copyfile(KIT / 'Native/adapters/INTEGRATION_REQUIRED.md', stage / 'INTEGRATION_REQUIRED.md')
        hashes = {str(f.relative_to(stage)): hashlib.sha256(f.read_bytes()).hexdigest() for f in stage.rglob('*') if f.is_file()}
        report = {
            'schemaVersion': 1, 'generatedFiles': hashes, 'appCodeModified': False,
            'strings': 'plain Swift and JSON strings; no runtime string transformation',
            'archive': at(profile, 'resources.archiveName') + '.png',
            'archiveRoundTripVerified': True,
            'requiredReview': ['A session adapter', 'brand-specific design and rules', 'resource key compatibility', 'AppDelegate/Scene merge', 'target vocabulary naming', 'target build and device/backend acceptance'],
            'targetAppBuilt': False, 'realAPIRequests': 0, 'physicalDeviceInstalled': False,
        }
        (stage / 'generation-manifest.json').write_text(json.dumps(report, ensure_ascii=False, indent=2) + '\n')
        shutil.copytree(stage, output)
    print('Generated integration staging folder: ' + str(output))


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
