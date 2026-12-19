import Quickshell.Hyprland
import Quickshell.Io
import QtQuick
import qs

PickerPanel {
    id: root

    placeholder: "Search shortcuts and gestures"
    referenceOnly: true
    labelOffset: 112
    rowHeight: 36
    maxRows: 12
    loading: bindings.running || swipes.running
    emptyText: entries.length ? "No matching shortcuts or gestures" : "Could not read Hyprland shortcuts"

    property var shortcuts: []
    property var gestures: []
    readonly property var keyNames: ({
        return: "Enter", escape: "Esc", space: "Space", slash: "/", backslash: "\\", period: ".", grave: "`",
        "mouse:272": "Left click", "mouse:273": "Right click", mouse_down: "Wheel down", mouse_up: "Wheel up",
        xf86audioraisevolume: "Volume up", xf86audiolowervolume: "Volume down", xf86audiomute: "Mute",
        xf86audiomicmute: "Mic mute", xf86monbrightnessup: "Brightness up", xf86monbrightnessdown: "Brightness down",
        xf86audioplay: "Play / pause", xf86audionext: "Next track", xf86audioprev: "Previous track"
    })

    function binding(bind: var): var {
        const key = bind.key || `Code ${bind.keycode}`;
        const keys = [];
        if (bind.modmask & 64) keys.push("Super");
        if (bind.modmask & 4) keys.push("Ctrl");
        if (bind.modmask & 8) keys.push("Alt");
        if (bind.modmask & 1) keys.push("Shift");
        keys.push(keyNames[key.toLowerCase()] ?? key.charAt(0).toUpperCase() + key.slice(1));

        const description = bind.description || bind.dispatcher;
        const split = description.indexOf(": ");
        const category = bind.submap ? `${bind.submap} mode` : split < 0 ? "Other" : description.slice(0, split);
        const label = split < 0 ? description : description.slice(split + 2);
        const detail = keys.join(" + ");
        return {
            category: category.charAt(0).toUpperCase() + category.slice(1),
            label, detail, name: label.toLowerCase(),
            key: `${category} ${detail} ${key}`.toLowerCase()
        };
    }

    Process {
        id: bindings
        command: ["hyprctl", "-j", "binds"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.shortcuts = JSON.parse(text).map(bind => root.binding(bind));
                } catch (error) {
                    root.shortcuts = [];
                    console.warn("Could not read Hyprland bindings:", error);
                }
            }
        }
    }

    Process {
        id: swipes
        command: ["hyprctl", "repl", 'return package.loaded["config.keybinds"].gestures']
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                root.gestures = text.trim().split("\n").filter(line => line.includes("\t")).map(line => {
                    const [detail, label] = line.split("\t");
                    return { category: "Gestures", label, detail, name: label.toLowerCase(), key: `gestures swipe touchpad ${detail}` };
                });
            }
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event): void {
            if (event.name === "configreloaded") {
                bindings.running = true;
                swipes.running = true;
            }
        }
    }

    // Keep related bindings in registration order, including each app's three variants.
    entries: {
        const groups = Object.create(null);
        groups.Pickers = [];
        groups.Gestures = gestures.slice();
        for (const entry of shortcuts) {
            if (!groups[entry.category])
                groups[entry.category] = [];
            groups[entry.category].push(entry);
        }
        return [].concat(...Object.values(groups));
    }

    matches: {
        const terms = query.toLowerCase().split(/[\s+]+/).filter(Boolean);
        if (!terms.length)
            return entries;
        const modifiers = ["super", "ctrl", "alt", "shift"];
        const hasModifier = terms.some(term => modifiers.includes(term));
        const phrase = terms.join(" ");
        const ranked = [];
        for (const [index, entry] of entries.entries()) {
            const chord = entry.detail.toLowerCase().split(" + ");
            let rank = entry.category.toLowerCase() === phrase ? 100 : 0;
            for (const term of terms) {
                // In "Super + T", T is a key, not a letter in the action name.
                const keyOnly = modifiers.includes(term) || (hasModifier && term.length === 1);
                const points = chord.includes(term) ? 130 : keyOnly ? -1 : score(entry, term);
                if (points < 0) {
                    rank = -1;
                    break;
                }
                rank += points;
            }
            if (rank >= 0)
                ranked.push({ entry, index, rank: rank - chord.length });
        }
        return ranked.sort((a, b) => b.rank - a.rank || a.index - b.index).map(result => result.entry);
    }

    leading: StyledText {
        leftPadding: 14
        text: parent.startsGroup ? parent.entry.category : ""
        color: Theme.blue
        font.weight: Font.Medium
    }
}
