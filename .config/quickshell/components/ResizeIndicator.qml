import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs

PanelWindow {
    id: root

    property bool resizing: false

    // Recover the current mode when Quickshell starts or the compositor reloads.
    Process {
        id: currentMode
        command: ["hyprctl", "submap"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.resizing = text.trim() === "resize"
        }
    }

    Connections {
        target: Hyprland
        function onRawEvent(event): void {
            if (event.name === "submap")
                root.resizing = event.data === "resize";
            else if (event.name === "configreloaded")
                currentMode.running = true;
        }
    }

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    visible: resizing
    anchors.bottom: true
    margins.bottom: 16
    implicitWidth: hints.implicitWidth + 32
    implicitHeight: 38
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:osd"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    mask: Region {}
    color: "transparent"

    Rectangle {
        anchors.fill: parent
        color: Theme.popup
        radius: Theme.radius
        border.color: Theme.popupBorder

        Row {
            id: hints
            anchors.centerIn: parent
            spacing: 16

            StyledText { text: "Resize"; color: Theme.teal }
            StyledText { text: "H J K L  /  Arrows" }
            StyledText { text: "Esc to exit"; color: Theme.subtext1 }
        }
    }
}
