"""Sync Quickshell's named colors to native configs. Without --apply, only check."""

import argparse
import re
from pathlib import Path


root = Path(__file__).resolve().parents[2]
parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("--apply", action="store_true", help="write the updated colors")
args = parser.parse_args()
theme = (root / "quickshell/Theme.qml").read_text()
colors = dict(re.findall(r'readonly property color (\w+): "#([0-9a-fA-F]{6})"', theme))
changes = {}


def sync(filename, rules):
    """Update only the six RGB digits, keeping each application's opacity."""
    path = root / filename
    original = text = path.read_text()
    for prefix, name in rules.items():
        pattern = rf"^(\s*{prefix})[0-9a-fA-F]{{6}}"
        text, count = re.subn(pattern, rf"\g<1>{colors[name]}", text, flags=re.MULTILINE)
        if count != 1:
            raise SystemExit(f"{filename}: expected one {name} entry for {prefix}, found {count}")
    if text != original:
        changes[path] = text


sync("hypr/config/colors.lua", {
    rf'{key} = "rgb\(': key for key in
    "crust base surface0 surface1 subtext1 text red orange teal blue spotify".split()
})
sync("hypr/hyprlock.conf", {
    r"\$text = rgb\(": "text",
    r"\$subtext = rgb\(": "subtext1",
    r"\$popup = rgba\(": "mantle",
    r"\$border = rgba\(": "text",
    r"color = rgb\(": "crust",
    r"check_color = rgb\(": "teal",
    r"fail_color = rgb\(": "red",
    r"capslock_color = rgb\(": "orange",
    r"bothlock_color = rgb\(": "orange",
    r'text = cmd.*?foreground="##': "pink",
    r'placeholder_text = .*?foreground="##': "blue",
    r'text = <span foreground="##': "teal",
})
sync("mako/config", {
    "background-color=#": "base",
    "text-color=#": "text",
    r"(?<!\[urgency=critical\]\n)border-color=#": "surface2",
    "progress-color=over #": "blue",
    r"\[urgency=critical\]\nborder-color=#": "red",
})
sync("wlogout/style.css", {
    "@define-color crust #": "crust",
    "@define-color mantle #": "mantle",
    "@define-color text #": "text",
    "@define-color subtext #": "subtext1",
    "@define-color critical #": "red",
})
for icon, name in {"display-off": "green", "hibernate": "sky", "lock": "blue",
                   "logout": "teal", "reboot": "orange", "shutdown": "red", "suspend": "violet"}.items():
    sync(f"wlogout/icons/{icon}.svg", {r'<svg .*?stroke="#': name})

# Validate every target before writing anything.
for path, text in changes.items():
    print(path.relative_to(root))
    if args.apply:
        path.write_text(text)
if changes and not args.apply:
    raise SystemExit("Palette differs. Run with --apply to sync.")
