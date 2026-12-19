import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import QtQuick
import qs

Scope {
    IpcHandler {
        target: "logout"

        function open(x: int, y: int): void {
            if (menu.running)
                return;
            const css = Quickshell.env("HOME") + "/.config/wlogout/panel.css";
            menu.command = ["wlogout", "-C", css, "-L", x, "-R", x, "-T", y, "-B", y];
            menu.running = true;
        }
    }

    // wlogout closes its window first, but waits for its action to return.
    // Keep the backdrop through Hyprlock startup and fade it out after unlock.
    Process {
        id: menu
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            required property ShellScreen modelData

            screen: modelData
            anchors {
                top: true
                bottom: true
                left: true
                right: true
            }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "quickshell:logout-backdrop"
            WlrLayershell.layer: WlrLayer.Top
            mask: Region {}
            color: "transparent"
            visible: menu.running || shade.opacity > 0

            Rectangle {
                id: shade
                anchors.fill: parent
                color: Theme.alpha(Theme.crust, 0.54)
                opacity: menu.running ? 1 : 0

                Behavior on opacity {
                    enabled: !menu.running
                    NumberAnimation {
                        duration: Theme.animFast
                        easing.type: Easing.OutCubic
                    }
                }
            }
        }
    }
}
