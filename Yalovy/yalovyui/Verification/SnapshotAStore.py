"""Read-only checksums for A business arrays; never prints stored account details."""
import hashlib
import json
import pathlib
import sqlite3
import subprocess
import sys

device, output = sys.argv[1:3]
root = pathlib.Path(subprocess.check_output([
    "xcrun", "simctl", "get_app_container", device, "com.petsshareing.yalovy", "data"
], text=True).strip())
fields = ["pet_post_list", "pet_profile_list", "transaction_list", "pet_post_like_list",
          "pet_post_save_list", "user_follow_list", "user_list", "block_list", "report_list"]
snapshots = []
databases = [p for p in (root / "Library").rglob("*")
             if p.is_file() and p.suffix in (".sqlite", ".sqlite3", ".db", ".localstorage")
             and ("WebKit" in str(p) or "LocalStorage" in str(p))]
for path in databases:
    try:
        connection = sqlite3.connect("file:" + str(path) + "?mode=ro", uri=True)
        tables = {row[0] for row in connection.execute("SELECT name FROM sqlite_master WHERE type='table'")}
        if "ItemTable" not in tables:
            connection.close()
            continue
        for key, raw in connection.execute("SELECT key,value FROM ItemTable"):
            if not isinstance(raw, bytes):
                raw = str(raw).encode()
            for encoding in ("utf-16-le", "utf-8"):
                try:
                    value = json.loads(raw.decode(encoding))
                    for _ in range(8):
                        if isinstance(value, str):
                            value = json.loads(value)
                        elif isinstance(value, dict) and "pet_post_list" not in value and "data" in value:
                            value = value["data"]
                        else:
                            break
                    if isinstance(value, dict) and "pet_post_list" in value:
                        snapshots.append({name: {
                            "count": len(value.get(name, [])),
                            "sha256": hashlib.sha256(json.dumps(value.get(name), sort_keys=True,
                                                               ensure_ascii=False, separators=(",", ":")).encode()).hexdigest()
                        } for name in fields})
                except (ValueError, UnicodeError, TypeError):
                    pass
        connection.close()
    except sqlite3.Error:
        pass
pathlib.Path(output).write_text(json.dumps(snapshots, indent=2))
print("A-store snapshots:", len(snapshots))
if snapshots:
    print("Business record counts:", {key: value["count"] for key, value in snapshots[0].items()})
