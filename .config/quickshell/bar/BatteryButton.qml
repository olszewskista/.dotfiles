import QtQuick
import qs
import qs.components
import qs.services

BarButton {
    id: root

    property bool showTime: false

    visible: Battery.available
    icon: Battery.charging ? Icons.batteryCharging : Battery.pluggedIn ? Icons.plug : Icons.pick(Icons.battery, Battery.device.percentage)
    iconColor: Battery.charging ? Theme.success : Battery.percent <= 15 ? Theme.critical : Battery.percent <= 30 ? Theme.warning : Theme.text
    textColor: !Battery.charging && Battery.percent <= 15 ? Theme.critical : Theme.text
    text: showTime && Battery.timeLeft ? Battery.timeLeft : `${Battery.percent}%`
    onClicked: button => {
        if (button === Qt.RightButton)
            Battery.cycleProfile();
        else
            showTime = !showTime;
    }

    BatteryPopup {
        target: root
        hoverTarget: root.hovered
    }
}
