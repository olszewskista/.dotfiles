import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs

PickerPanel {
    id: root

    placeholder: "Search apps and windows"
    emptyText: "No matching apps or windows"

    PickerHistory {
        id: history
        category: "apps"
    }

    entries: {
        const apps = DesktopEntries.applications.values.map(app => ({
            app,
            label: app.name,
            name: app.name.toLowerCase(),
            key: [app.genericName, app.id, app.command[0], ...app.keywords, ...app.categories].join(" ").toLowerCase(),
            recent: history.ids.indexOf(app.id)
        }));
        const windows = ToplevelManager.toplevels.values.map(win => {
            const app = DesktopEntries.heuristicLookup(win.appId);
            const workspace = win.HyprlandToplevel.handle?.workspace?.name;
            const label = win.title || app?.name || win.appId;
            return {
                app, win, label,
                name: label.toLowerCase(),
                key: `${app?.name ?? ""} ${win.appId}`.toLowerCase(),
                detail: workspace ? `Window  ${workspace}` : "Window",
                recent: -1
            };
        });
        return apps.concat(windows);
    }

    matches: {
        const ranked = [];
        for (const entry of entries) {
            let rank = entry.recent < 0 ? 0 : 25 - entry.recent;
            for (const word of words) {
                const points = score(entry, word);
                if (points < 0) {
                    rank = -1;
                    break;
                }
                rank += points * 2;
            }
            if (rank >= 0)
                ranked.push({ entry, rank });
        }
        ranked.sort((a, b) => b.rank - a.rank || Number(!!a.entry.win) - Number(!!b.entry.win) || a.entry.label.localeCompare(b.entry.label));
        return ranked.map(result => result.entry);
    }

    onChosen: entry => {
        if (entry.win) {
            entry.win.activate();
        } else {
            entry.app.execute();
            history.remember(entry.app.id);
        }
        dismissed();
    }

    leading: Item {
        readonly property string icon: parent.entry.app?.icon || "application-x-executable"

        Image {
            anchors.centerIn: parent
            sourceSize: Qt.size(28, 28)
            width: 28
            height: 28
            fillMode: Image.PreserveAspectFit
            source: Quickshell.iconPath(parent.icon, "application-x-executable")
        }
    }
}
