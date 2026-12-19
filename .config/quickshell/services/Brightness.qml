pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    property string device: ""
    property int current: 0
    property int max: 0
    readonly property bool available: device.length > 0 && max > 0
    readonly property real level: max > 0 ? current / max : 0

    signal adjusted()

    function change(steps: int): void {
        writer.pending += steps;
        writer.flush();
    }

    Process {
        id: writer
        property int pending: 0

        function flush(): void {
            if (running || !pending)
                return;
            const amount = `${Math.abs(pending) * 5}%${pending > 0 ? "+" : "-"}`;
            pending = 0;
            command = ["brightnessctl", "-q", "-c", "backlight", "set", amount];
            running = true;
        }

        onExited: code => {
            if (code === 0) {
                currentFile.reload();
                root.adjusted();
            }
            flush();
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "ls -1 /sys/class/backlight | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: root.device = text.trim()
        }
    }

    FileView {
        path: root.device ? `/sys/class/backlight/${root.device}/max_brightness` : ""
        onLoaded: root.max = parseInt(text())
    }

    FileView {
        id: currentFile
        path: root.device ? `/sys/class/backlight/${root.device}/brightness` : ""
        onLoaded: root.current = parseInt(text())
    }

    // Keep the bar in sync with hypridle without showing the OSD on idle or wake.
    Timer {
        interval: 1000
        repeat: true
        running: root.available
        onTriggered: currentFile.reload()
    }

}
