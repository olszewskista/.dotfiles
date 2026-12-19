import Quickshell
import Quickshell.Io
import QtQuick
import qs.services

Scope {
    id: root

    readonly property var thresholds: [3, 5, 10, 20]

    PersistentProperties {
        id: state
        reloadableId: "battery-alerts"
        property int lastThreshold: 100
        property int notificationId: 0
    }

    // UPower can report charge, state and AC changes separately on wake or unplug.
    Connections {
        target: Battery
        function onAvailableChanged(): void { settle.restart(); }
        function onPluggedInChanged(): void { settle.restart(); }
        function onDischargingChanged(): void { settle.restart(); }
        function onPercentChanged(): void { settle.restart(); }
    }

    Timer {
        id: settle
        interval: 500
        running: true
        onTriggered: root.update()
    }

    function dismiss(): void {
        if (state.notificationId > 0) {
            Quickshell.execDetached(["makoctl", "dismiss", "-n", String(state.notificationId)]);
            state.notificationId = 0;
        }
    }

    function update(): void {
        if (!Battery.available)
            return;
        const percent = Battery.percent;
        if (Battery.pluggedIn) {
            dismiss();
            // Rearm each warning only after charging two points above its threshold.
            const previous = thresholds.find(t => percent < t + 2) ?? 100;
            state.lastThreshold = Math.max(state.lastThreshold, previous);
            return;
        }
        if (!Battery.discharging || notify.running)
            return;

        // After suspend, send only the most urgent threshold crossed.
        const threshold = thresholds.find(t => percent <= t);
        if (!threshold || threshold >= state.lastThreshold)
            return;
        const critical = threshold <= 10;
        const title = threshold === 3 ? "Battery nearly empty" : critical ? "Critical battery" : "Low battery";
        const time = Battery.timeLeft ? `, about ${Battery.timeLeft} left` : "";
        const body = `${percent}% remaining${time}.${critical ? " Connect your charger." : ""}`;
        notify.threshold = threshold;
        notify.command = ["notify-send", "-a", "Battery", "-p", "-h", "string:x-canonical-private-synchronous:laptop-battery",
            "-u", critical ? "critical" : "normal", "-t", threshold <= 5 ? "0" : "10000", title, body];
        notify.running = true;
    }

    Process {
        id: notify
        property int threshold
        stdout: StdioCollector {
            onStreamFinished: {
                const id = Number(text.trim());
                if (id > 0) {
                    state.notificationId = id;
                    state.lastThreshold = notify.threshold;
                    settle.restart();
                }
            }
        }
    }
}
