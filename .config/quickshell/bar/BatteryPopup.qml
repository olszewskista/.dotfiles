import Quickshell.Hyprland
import Quickshell.Services.UPower
import QtQuick
import qs
import qs.components
import qs.services

HoverPopup {
    id: root

    active: Battery.available
    padding: 14
    readonly property real refreshRate: Hyprland.monitors.values.find(m => m.name === "eDP-1")?.lastIpcObject?.refreshRate ?? 0
    readonly property color accent: Battery.pluggedIn ? Theme.green : Battery.percent <= 30 ? target.iconColor : Theme.teal
    onVisibleChanged: {
        if (visible) {
            Battery.refreshCycles();
            Charging.refresh();
        }
    }

    component Metric: Row {
        required property string label
        required property string value
        width: parent.width

        StyledText {
            width: parent.width - reading.width
            text: parent.label
            color: Theme.subtext1
            font.weight: Font.Medium
        }
        StyledText {
            id: reading
            text: parent.value
        }
    }

    Column {
        width: 304
        spacing: 12

        Column {
            width: parent.width
            spacing: 7

            Row {
                width: parent.width

                StyledText {
                    width: parent.width - percent.width
                    text: `${root.target.icon}  ${Battery.status}`
                    color: root.accent
                    font.pixelSize: Theme.fontSize + 2
                }
                StyledText {
                    id: percent
                    text: `${Battery.percent}%`
                    font.pixelSize: Theme.fontSize + 2
                }
            }

            Meter {
                width: parent.width
                value: Battery.device.percentage
                fillColor: root.accent
            }
        }

        Column {
            width: parent.width
            spacing: 6

            Metric {
                visible: Battery.timeLeft.length > 0
                label: Battery.charging ? "Time to full" : "Time remaining"
                value: Battery.timeLeft
            }
            Metric {
                visible: Battery.charging || Battery.discharging
                label: Battery.charging ? "Charge rate" : "Battery draw"
                value: `${Math.abs(Battery.device.changeRate).toFixed(1)} W`
            }
            Metric {
                visible: Battery.device.energyCapacity > 0
                label: "Stored energy"
                value: `${Battery.device.energy.toFixed(2)} / ${Battery.device.energyCapacity.toFixed(2)} Wh`
            }
            Metric {
                visible: Battery.pack?.healthSupported ?? false
                label: "Battery health"
                value: `${Battery.pack?.healthPercentage.toFixed(1) ?? ""}%`
            }
            Metric {
                visible: Battery.cycles >= 0
                label: "Charge cycles"
                value: String(Battery.cycles)
            }
            Metric {
                visible: root.refreshRate > 0
                label: "Laptop display"
                value: `${Math.round(root.refreshRate)} Hz`
            }
        }

        Rectangle {
            width: parent.width
            height: 1
            color: Theme.popupBorder
        }

        OptionRow {
            width: parent.width
            title: "Power profile"
            options: Battery.profiles
            current: PowerProfiles.profile
            accentColor: Theme.blue
            onChosen: value => PowerProfiles.profile = value
        }

        Column {
            visible: Charging.supported.length > 1
            width: parent.width
            spacing: 8

            OptionRow {
                width: parent.width
                title: "Charging mode"
                options: Charging.supported
                current: Charging.current
                accentColor: Theme.teal
                enabled: !Charging.pending
                onChosen: value => Charging.select(value)
            }

            StyledText {
                width: parent.width
                wrapMode: Text.WordWrap
                color: Charging.error ? Theme.critical : Theme.subtext1
                font.weight: Font.Medium
                text: Charging.error || (Charging.pending ? `Switching to ${Charging.pending}...`
                    : "Long life uses Lenovo's charge limit.")
            }
        }
    }
}
