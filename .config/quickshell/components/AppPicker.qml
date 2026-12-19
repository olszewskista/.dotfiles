import Quickshell
import QtQuick
import qs
import qs.providers
import "../providers/Calculator.js" as Calculator

PickerPanel {
    id: root

    required property bool barVisible
    signal toggleBar()
    property bool openWallpaper: false
    property var pending: null
    property string previousQuery: ""
    readonly property bool windowsOnly: prefix === "@"
    readonly property bool calculating: prefix === "="
    confirming: pending !== null

    onQueryChanged: {
        if (!prefix && /^[>@=]/.test(query)) {
            prefix = query[0];
            query = query.slice(1).replace(/^\s+/, "");
        } else if (prefix && query && !query.trim())
            query = "";
    }

    placeholder: confirming ? `${pending.label}?` : windowsOnly ? "Search windows or filter by ws:2"
        : actions.active ? "Search system actions" : calculating ? "Calculate or convert" : "Search apps and windows"
    modeColor: confirming ? Theme.critical : calculating ? Theme.teal : prefix ? Theme.blue : Theme.icon
    hint: confirming ? "Esc  Cancel     Select Confirm to proceed"
        : windowsOnly ? (currentEntry?.movable ? "Enter  Focus       Shift+Enter  Bring here       Ctrl+Enter  Float" : "Enter  Focus")
        : calculating ? "Enter to copy        Backspace when empty to go back"
        : actions.active ? "Enter to choose        Backspace when empty to go back"
        : "@  Windows          >  Actions          =  Calculator"
    emptyText: calculating ? calculation.message : windowsOnly ? "No matching windows"
        : actions.active ? "No matching actions" : "No matching apps or windows"

    WindowProvider {
        id: windows
        dedicated: root.windowsOnly
    }

    SystemActions {
        id: actions
        active: root.prefix === ">"
        barVisible: root.barVisible
        onToggleBar: root.toggleBar()
        onShowWallpaper: root.openWallpaper = true
    }

    readonly property var calculation: {
        if (!calculating || !query.trim())
            return { message: "Try 2880 / 1.6 or 4096 MiB to GiB" };
        try {
            return { result: Calculator.calculate(query.trim()), message: "" };
        } catch (error) {
            return { message: error.message };
        }
    }

    PickerHistory {
        id: history
        category: "apps"
    }

    readonly property var applications: DesktopEntries.applications.values.map(app => ({
        app,
        label: app.name,
        name: app.name.toLowerCase(),
        key: [app.genericName, app.id, app.command[0], ...app.keywords, ...app.categories].join(" ").toLowerCase(),
        recent: history.ids.indexOf(app.id)
    }))
    entries: actions.active ? actions.entries : windowsOnly ? windows.entries : applications.concat(windows.entries)

    matches: {
        if (confirming)
            return [
                { label: "Cancel", glyph: Icons.chevronLeft },
                { label: `Confirm: ${pending.label}`, glyph: pending.glyph, run: pending.run, confirm: true }
            ];
        if (calculating)
            return calculation.result ? [{ label: calculation.result, glyph: Icons.calculator, detail: "Copy result" }] : [];

        const terms = windowsOnly ? words.filter(word => !word.startsWith("ws:")) : words;
        const workspace = windowsOnly ? words.find(word => word.startsWith("ws:"))?.slice(3) : "";
        const ranked = [];
        for (const [index, entry] of entries.entries()) {
            if (workspace && entry.workspace.toLowerCase() !== workspace)
                continue;
            let rank = entry.recent >= 0 ? 25 - entry.recent : 0;
            for (const word of terms) {
                const exactApp = windowsOnly && (entry.win.appId.toLowerCase() === word || entry.app?.name.toLowerCase() === word);
                const points = exactApp ? 125 : score(entry, word);
                if (points < 0 || (actions.active && points < 12)) {
                    rank = -1;
                    break;
                }
                rank += points * 2;
            }
            if (rank >= 0)
                ranked.push({ entry, rank, index });
        }
        ranked.sort((a, b) => {
            if (actions.active)
                return Number(a.entry.confirm) - Number(b.entry.confirm) || b.rank - a.rank || a.index - b.index;
            if (windowsOnly)
                return b.rank - a.rank || a.entry.order - b.entry.order;
            return b.rank - a.rank || Number(!!a.entry.win) - Number(!!b.entry.win) || a.entry.label.localeCompare(b.entry.label);
        });
        return ranked.map(result => result.entry);
    }

    onCancelConfirmation: {
        pending = null;
        query = previousQuery;
    }

    onChosen: (entry, modifiers) => {
        if (confirming && !entry.run) {
            cancelConfirmation();
            return;
        }
        if (entry.confirm && !confirming) {
            previousQuery = query;
            pending = entry;
            query = "";
            return;
        }
        if (calculating) {
            Quickshell.clipboardText = entry.label;
        } else if (entry.run) {
            entry.run();
        } else if (entry.win) {
            windows.choose(entry, modifiers);
        } else if (entry.app) {
            entry.app.execute();
            history.remember(entry.app.id);
        }
        dismissed();
    }

    leading: Item {
        readonly property var entry: parent.entry

        StyledText {
            anchors.centerIn: parent
            visible: !!parent.entry.glyph
            text: parent.entry.glyph ?? ""
            color: parent.entry.confirm ? Theme.critical : root.calculating ? Theme.teal : Theme.blue
            font.pixelSize: Theme.iconSize + 4
        }

        Image {
            visible: !parent.entry.glyph
            anchors.centerIn: parent
            sourceSize: Qt.size(28, 28)
            width: 28
            height: 28
            fillMode: Image.PreserveAspectFit
            source: visible ? Quickshell.iconPath(parent.entry.app?.icon || "application-x-executable", "application-x-executable") : ""
        }
    }
}
