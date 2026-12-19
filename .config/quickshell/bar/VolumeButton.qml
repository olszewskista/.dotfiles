import Quickshell
import QtQuick
import qs
import qs.components
import qs.services

BarButton {
    visible: Sound.sink !== null
    icon: Sound.icon
    iconColor: Sound.muted ? Theme.critical : Theme.green
    text: Sound.muted ? "" : `${Sound.percent}%`
    tooltip: `${Sound.sink?.description || Sound.sink?.name || "No output"} · ${Sound.muted ? "muted" : `${Sound.percent}%`}\nClick: mixer · Right-click: mute`
    onClicked: button => {
        if (button === Qt.RightButton)
            Sound.toggleMute();
        else
            Quickshell.execDetached(["pavucontrol", "-t", "3"]);
    }
    onScrolled: steps => Sound.change(steps)
}
