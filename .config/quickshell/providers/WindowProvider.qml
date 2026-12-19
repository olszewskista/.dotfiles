import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick

QtObject {
    required property bool dedicated

    onDedicatedChanged: {
        if (dedicated)
            Hyprland.refreshToplevels();
    }

    readonly property var entries: ToplevelManager.toplevels.values.map(win => {
        const app = DesktopEntries.heuristicLookup(win.appId);
        const handle = win.HyprlandToplevel.handle;
        const workspace = handle?.workspace?.name ?? "";
        const label = win.title || app?.name || win.appId;
        const flags = [];
        if (dedicated && handle?.urgent)
            flags.push("Urgent");
        if (dedicated && handle?.lastIpcObject.floating)
            flags.push("Floating");
        const detail = flags.concat(workspace ? `${dedicated ? "Workspace" : "Window"}  ${workspace}` : "Window").join("   ");
        const history = handle?.lastIpcObject.focusHistoryID;
        return {
            app, win, label, detail, workspace,
            name: label.toLowerCase(),
            key: `${app?.name ?? ""} ${win.appId} ${dedicated ? detail : ""}`.toLowerCase(),
            recent: -1,
            order: handle?.activated ? -1 : history >= 0 ? history : Number.MAX_SAFE_INTEGER,
            movable: !!handle && handle.workspace?.id > 0
        };
    })

    function choose(entry: var, modifiers: int): void {
        if (!entry.win)
            return;
        const bring = modifiers & Qt.ShiftModifier;
        const floating = modifiers & Qt.ControlModifier;
        if (!dedicated || (!bring && !floating)) {
            entry.win.activate();
            return;
        }

        // Resolve the exact client at dispatch time. Never fall back to the focused window.
        const address = entry.win.HyprlandToplevel.handle?.address;
        if (!entry.movable || !address || !/^[0-9a-f]+$/i.test(address))
            return;
        const action = bring
            ? "hl.dsp.window.move({window=w, workspace=hl.get_active_workspace().id, follow=true})"
            : "hl.dsp.window.float({window=w, action='toggle'})";
        Quickshell.execDetached(["hyprctl", "eval",
            `local w=hl.get_window('address:0x${address}'); if w and w.workspace and not w.workspace.special then hl.dispatch(${action}) end`]);
    }
}
