#!/bin/sh
set -eu
verification_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
source_dir=$(CDPATH= cd -- "$verification_dir/.." && pwd)
project_dir=$(CDPATH= cd -- "$source_dir/../.." && pwd)
audit_dir=$(mktemp -d /tmp/yalovy-registration-archive-checks.XXXXXX)
app="$audit_dir/ArchiveChecks.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources"
cp "$project_dir/petJournal/growthPortrait.png" "$app/Resources/growthPortrait.png"
cp "${1:-$source_dir/registrationPortrait.png}" "$app/Resources/registrationPortrait.png"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<plist version="1.0"><dict>
<key>CFBundleIdentifier</key><string>local.yalovy.archivechecks</string>
<key>CFBundleExecutable</key><string>ArchiveChecks</string>
<key>CFBundlePackageType</key><string>APPL</string>
</dict></plist>
PLIST
swiftc "$project_dir/Yalovy/YearlyGrowthMosaic.swift" "$verification_dir/RegistrationArchiveChecks.swift" -o "$app/MacOS/ArchiveChecks"
"$app/MacOS/ArchiveChecks" "$source_dir/RegistrationWelcome"
printf 'Archive verification artifacts: %s\n' "$audit_dir"
