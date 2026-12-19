pragma Singleton

import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import QtQuick

Singleton {
    id: root

    readonly property UPowerDevice device: UPower.displayDevice
    readonly property bool available: device.ready && device.isPresent && device.isLaptopBattery
    readonly property bool pluggedIn: !UPower.onBattery
    readonly property bool charging: device.state === UPowerDeviceState.Charging
    readonly property bool discharging: UPower.onBattery && device.state === UPowerDeviceState.Discharging
    readonly property int percent: Math.round(device.percentage * 100)
    readonly property real secondsLeft: charging ? device.timeToFull : discharging ? device.timeToEmpty : 0
    readonly property string timeLeft: secondsLeft > 0 ? formatDuration(secondsLeft) : ""
    readonly property string status: charging ? "Charging" : discharging ? "On battery"
        : device.state === UPowerDeviceState.FullyCharged ? "Fully charged" : pluggedIn ? "Plugged in" : "On battery"

    // The aggregate display device omits health. Quickshell does not expose ChargeCycles.
    readonly property UPowerDevice pack: UPower.devices.values.find(d => d.ready && d.isLaptopBattery && d.isPresent) ?? null
    property int cycles: -1

    FileView {
        id: cycleCount
        path: root.pack?.nativePath ? `/sys/class/power_supply/${root.pack.nativePath}/cycle_count` : ""
        printErrors: false
        onLoaded: root.cycles = parseInt(text()) >= 0 ? parseInt(text()) : -1
        onLoadFailed: root.cycles = -1
    }

    function refreshCycles(): void {
        if (cycleCount.path)
            cycleCount.reload();
    }

    function formatDuration(seconds: real): string {
        const minutes = Math.max(1, Math.round(seconds / 60));
        const hours = Math.floor(minutes / 60);
        return hours ? `${hours}h ${minutes % 60}m` : `${minutes}m`;
    }

    readonly property var profiles: {
        const options = [
            { id: PowerProfile.PowerSaver, label: "Power saver" },
            { id: PowerProfile.Balanced, label: "Balanced" }
        ];
        if (PowerProfiles.hasPerformanceProfile)
            options.push({ id: PowerProfile.Performance, label: "Performance" });
        return options;
    }

    function cycleProfile(): void {
        const index = profiles.findIndex(p => p.id === PowerProfiles.profile);
        PowerProfiles.profile = profiles[(index + 1) % profiles.length].id;
    }
}
