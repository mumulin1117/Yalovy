#!/bin/sh
set -eu

# Both environment variants are compiled from temporary copies. The repository switch is untouched.
verification_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir=$(CDPATH= cd -- "$verification_dir/.." && pwd)
audit_dir=$(mktemp -d /tmp/yalovy-environment-checks.XXXXXX)
python3 - "$source_dir" "$audit_dir" <<'PY'
from pathlib import Path
import plistlib
import re
import sys

source, output = map(Path, sys.argv[1:])
configuration = source.joinpath('AnniversaryMemoir.swift').read_text().split('\nimport UIKit')[0]
assert len(re.findall(r'static let isDebug = (?:true|false)', configuration)) == 1
for name, enabled in [('normal', 'false'), ('test', 'true')]:
    root = output / name
    root.mkdir()
    root.joinpath('AnniversaryMemoir.swift').write_text(re.sub(r'static let isDebug = (?:true|false)',
        'static let isDebug = ' + enabled, configuration))
    app = root / 'EnvironmentChecks.app/Contents'
    app.joinpath('MacOS').mkdir(parents=True)
    app.joinpath('Info.plist').write_bytes(plistlib.dumps({
        'CFBundleIdentifier': 'com.fixture.yalovy-environment-checks',
        'CFBundleExecutable': 'EnvironmentChecks', 'CFBundlePackageType': 'APPL',
        'CFBundleShortVersionString': '1.2'
    }))
PY
for environment in normal test; do
    executable="$audit_dir/$environment/EnvironmentChecks.app/Contents/MacOS/EnvironmentChecks"
    swiftc "$audit_dir/$environment/AnniversaryMemoir.swift" \
        "$source_dir/YalovyRegistrationService.swift" "$verification_dir/EnvironmentChecks.swift" -o "$executable"
    "$executable" "$environment" > "$audit_dir/$environment.log" 2>&1
    tail -n 1 "$audit_dir/$environment.log"
done
swiftc "$audit_dir/normal/AnniversaryMemoir.swift" "$source_dir/YalovyRegistrationService.swift" \
    "$verification_dir/ProtocolChecks.swift" -o "$audit_dir/ProtocolChecks"
"$audit_dir/ProtocolChecks" > "$audit_dir/protocol.log" 2>&1
tail -n 1 "$audit_dir/protocol.log"
printf 'Fixture logs: %s\n' "$audit_dir"
