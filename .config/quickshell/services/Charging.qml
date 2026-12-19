pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    readonly property string batteryName: Battery.pack?.nativePath ?? ""
    readonly property var modes: [
        { id: "Fast", label: "Fast" },
        { id: "Standard", label: "Standard" },
        { id: "Long Life", label: "Long life" }
    ]
    property var supported: []
    property string current: ""
    property string pending: ""
    property string error: ""

    // The kernel brackets the active strategy and spells UPower's "Long Life" as "Long_Life".
    FileView {
        id: types
        path: root.batteryName ? `/sys/class/power_supply/${root.batteryName}/charge_types` : ""
        printErrors: false
        onLoaded: {
            const names = text().trim().split(/\s+/).map(name => name.replace(/_/g, " "));
            root.current = names.find(name => name.startsWith("["))?.slice(1, -1) ?? "";
            root.supported = root.modes.filter(mode => names.includes(mode.id) || mode.id === root.current);
            if (verify.running || writer.running)
                return;
            if (root.pending && root.current !== root.pending)
                root.error = "The battery did not confirm this mode.";
            root.pending = "";
        }
        onLoadFailed: {
            root.supported = [];
            root.current = "";
            root.pending = "";
        }
    }

    function refresh(): void {
        if (types.path && !pending)
            types.reload();
    }

    function select(mode: string): void {
        if (pending || mode === current || !batteryName || !supported.some(option => option.id === mode))
            return;
        error = "";
        pending = mode;
        writer.command = ["busctl", "--system", "--timeout=10s", "call", "org.freedesktop.UPower",
            `/org/freedesktop/UPower/devices/battery_${batteryName}`, "org.freedesktop.UPower.Device",
            "SetChargeStrategy", "s", mode];
        writer.running = true;
    }

    Process {
        id: writer
        onExited: code => {
            if (code !== 0) {
                root.error = "UPower could not change charging mode.";
                root.pending = "";
            }
            verify.restart();
        }
    }

    Timer {
        id: verify
        interval: 350
        onTriggered: types.reload()
    }
}
