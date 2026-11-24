#!/usr/bin/env python3
import argparse
import subprocess
import tempfile
from pathlib import Path

from create_project import write_native
from profile import at, load, validate

KIT = Path(__file__).resolve().parents[1]


def main():
    parser = argparse.ArgumentParser(description='Produce and round-trip-check a static PNG outside the app build.')
    parser.add_argument('--config', required=True, type=Path)
    parser.add_argument('--input', required=True, type=Path)
    parser.add_argument('--output', required=True, type=Path)
    args = parser.parse_args()
    profile = validate(load(args.config), pack=True)
    if args.input.is_symlink() or args.output.is_symlink():
        raise ValueError('Input and output paths must not be symbolic links')
    source = args.input.resolve()
    output = args.output.resolve()
    if output.exists() or not source.is_dir() or output == source or source in output.parents:
        raise ValueError('Input must exist; output must be a new file outside the input directory')
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(prefix='migration-resource-pack-') as folder:
        work = Path(folder)
        write_native(profile, work)
        pack = work / 'PackResources'
        verifier = work / 'VerifyArchive'
        subprocess.run(['xcrun', 'swiftc', '-parse-as-library', str(KIT/'scripts/PackResources.swift'), '-o', str(pack)], check=True)
        subprocess.run(['xcrun', 'swiftc', '-parse-as-library', str(work/'YearlyGrowthMosaic.swift'), str(KIT/'scripts/VerifyArchive.swift'), '-o', str(verifier)], check=True)
        candidate = work / (at(profile, 'resources.archiveName') + '.png')
        subprocess.run([str(pack), str(source), str(candidate), str(args.config.resolve())], check=True)
        subprocess.run([str(verifier), str(source), str(candidate)], check=True)
        with output.open('xb') as destination:
            destination.write(candidate.read_bytes())
    print('Verified static archive: ' + str(output))


if __name__ == '__main__':
    try:
        main()
    except (ValueError, OSError, subprocess.CalledProcessError) as error:
        raise SystemExit(str(error))
