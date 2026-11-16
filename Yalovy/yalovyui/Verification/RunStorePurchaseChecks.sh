#!/bin/sh
set -eu

verification_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir=$(CDPATH= cd -- "$verification_dir/.." && pwd)
audit_dir=$(mktemp -d /tmp/yalovy-store-purchase-checks.XXXXXX)

# Keep the actual manager and request delegate implementation in the same file as
# fixtures so Swift's file-private test extension can inspect persisted state.
python3 - "$source_dir" "$audit_dir" <<'PY'
from pathlib import Path
import sys
source, output = map(Path, sys.argv[1:])
fixture = source.joinpath('Verification/StorePurchaseChecks.swift').read_text()
anchor = '@MainActor private extension SeasonalKeepsake {'
before, after = fixture.split(anchor, 1)
production = source.joinpath('SeasonalKeepsake.swift').read_text()
assert production.count('import StoreKit') == 1
output.joinpath('StorePurchaseChecks.swift').write_text(
    before + production.replace('import StoreKit', '').replace('import UIKit', '') + anchor + after)
PY
swiftc -swift-version 5 -parse-as-library "$audit_dir/StorePurchaseChecks.swift" -o "$audit_dir/StorePurchaseChecks"
python3 - "$audit_dir" <<'PY'
from pathlib import Path
import subprocess
import sys
output = Path(sys.argv[1])
with output.joinpath('results.log').open('w') as log:
    try:
        result = subprocess.run([str(output / 'StorePurchaseChecks')], stdout=log, stderr=subprocess.STDOUT, timeout=80)
    except subprocess.TimeoutExpired:
        sys.exit('Purchase fixture timed out: a continuation may not have resumed. Logs: ' + str(output))
    if result.returncode:
        sys.exit('Purchase fixture failed. Logs: ' + str(output))
PY
tail -n 1 "$audit_dir/results.log"
printf 'Fixture logs: %s\n' "$audit_dir"
