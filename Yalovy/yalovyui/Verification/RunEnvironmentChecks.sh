#!/bin/sh
set -eu

# Compile the actual production configuration in a temporary bundle; no live requests.
verification_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir=$(CDPATH= cd -- "$verification_dir/.." && pwd)
audit_dir=$(mktemp -d /tmp/yalovy-environment-checks.XXXXXX)
python3 - "$source_dir" "$audit_dir" <<'PY'
from pathlib import Path
import plistlib
import sys

source, output = map(Path, sys.argv[1:])
configuration = source.joinpath('AnniversaryMemoir.swift').read_text().split('\nimport UIKit')[0]
output.joinpath('AnniversaryMemoir.swift').write_text(configuration)
# Compile the production string decoder without its UIKit container.
helper = source.parent.joinpath('GrowthJournalPigMastication.swift').read_text()
start = helper.index('nonisolated static func memoryKeepsake(')
end = helper.index('\n    private static func wellnessAssessment', start)
output.joinpath('StringLoader.swift').write_text(
    'import Foundation\nenum GrowthJournalPigMastication {\n' + helper[start:end] + '\n}\n')
app = output / 'EnvironmentChecks.app/Contents'
app.joinpath('MacOS').mkdir(parents=True)
app.joinpath('Info.plist').write_bytes(plistlib.dumps({
    'CFBundleIdentifier': 'com.fixture.yalovy-environment-checks',
    'CFBundleExecutable': 'EnvironmentChecks', 'CFBundlePackageType': 'APPL',
    'CFBundleShortVersionString': '1.2'
}))
PY
executable="$audit_dir/EnvironmentChecks.app/Contents/MacOS/EnvironmentChecks"
swiftc "$audit_dir/StringLoader.swift" "$audit_dir/AnniversaryMemoir.swift" \
    "$source_dir/YalovymerlinAssimilationSuberin.swift" "$verification_dir/EnvironmentChecks.swift" -o "$executable"
"$executable" normal > "$audit_dir/production.log" 2>&1
tail -n 1 "$audit_dir/production.log"
swiftc "$audit_dir/StringLoader.swift" "$audit_dir/AnniversaryMemoir.swift" "$source_dir/YalovymerlinAssimilationSuberin.swift" \
    "$verification_dir/ProtocolChecks.swift" -o "$audit_dir/ProtocolChecks"
"$audit_dir/ProtocolChecks" > "$audit_dir/protocol.log" 2>&1
tail -n 1 "$audit_dir/protocol.log"
printf 'Fixture logs: %s\n' "$audit_dir"
