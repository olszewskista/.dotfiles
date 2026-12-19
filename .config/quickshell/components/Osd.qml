import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs
import qs.services

PanelWindow {
    id: root

    property string kind: "volume"
    property bool showing: false
    readonly property bool brightness: kind === "brightness"
    readonly property bool mic: kind === "mic"
    readonly property bool muted: mic ? Sound.micMuted : !brightness && Sound.muted
    readonly property real level: brightness ? Brightness.level : mic ? (Sound.source?.audio?.volume ?? 0) : Sound.volume
    readonly property color accent: muted ? Theme.critical : brightness ? Theme.yellow : Theme.green

    function reveal(kind: string): void {
        root.kind = kind;
        // Timer.restart() briefly clears running, even during a held key.
        root.showing = true;
        dismiss.restart();
    }

    IpcHandler {
        target: "osd"

        function volume(steps: int): void {
            if (Sound.sink?.audio) {
                Sound.change(steps);
                root.reveal("volume");
            }
        }

        function mute(): void {
            Sound.toggleMute();
        }

        function brightness(steps: int): void {
            Brightness.change(steps);
        }
    }

    // Also reflect changes from the bar, mixer and other PipeWire clients.
    Connections {
        target: Sound
        function onPercentChanged(): void {
            if (Sound.sink?.ready)
                root.reveal("volume");
        }
        function onMutedChanged(): void {
            if (Sound.sink?.ready)
                root.reveal("volume");
        }
        function onMicMutedChanged(): void {
            if (Sound.source?.ready)
                root.reveal("mic");
        }
    }

    Connections {
        target: Brightness
        function onAdjusted(): void {
            root.reveal("brightness");
        }
    }

    Timer {
        id: dismiss
        interval: 1100
        onTriggered: root.showing = false
    }

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: root.showing || frame.opacity > 0
    anchors.bottom: true
    margins.bottom: 64
    implicitWidth: 300
    implicitHeight: 64
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:osd"
    WlrLayershell.layer: WlrLayer.Overlay
    mask: Region {}
    color: "transparent"

    Rectangle {
        id: frame
        anchors.fill: parent
        color: Theme.popup
        radius: Theme.radius + 4
        border.color: Theme.popupBorder
        opacity: root.showing ? 1 : 0

        Behavior on opacity {
            enabled: !root.showing
            NumberAnimation { duration: Theme.animFast }
        }

        StyledText {
            anchors.verticalCenter: parent.verticalCenter
            width: 58
            horizontalAlignment: Text.AlignHCenter
            font.pixelSize: 25
            color: root.accent
            text: root.brightness ? Icons.pick(Icons.brightness, root.level)
                : root.mic ? (root.muted ? Icons.microphoneOff : Icons.microphone) : Sound.icon
        }

        StyledText {
            x: 58
            y: 13
            font.pixelSize: 14
            text: root.brightness ? "Brightness" : root.mic ? (root.muted ? "Mic muted" : "Microphone")
                : root.muted ? "Muted" : Sound.headphones ? "Headphones" : "Volume"
        }

        StyledText {
            anchors.right: meter.right
            y: 13
            font.pixelSize: 14
            text: `${Math.round(root.level * 100)}%`
            color: root.accent
        }

        Meter {
            id: meter
            x: 58
            y: 40
            width: parent.width - x - 18
            height: 6
            value: root.level
            fillColor: root.accent
        }
    }
}
