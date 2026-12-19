import QtQuick
import qs

Column {
    id: root

    required property string title
    required property var options
    required property var current
    required property color accentColor
    signal chosen(var value)

    spacing: 8

    StyledText { text: root.title }

    Row {
        width: parent.width
        spacing: 5

        Repeater {
            model: root.options

            Rectangle {
                required property var modelData
                readonly property bool selected: root.current === modelData.id
                width: (parent.width + parent.spacing) / root.options.length - parent.spacing
                height: Theme.barHeight
                radius: Theme.innerRadius
                color: selected ? root.accentColor : mouse.containsMouse ? Theme.surface2 : Theme.surface0

                StyledText {
                    anchors.centerIn: parent
                    text: parent.modelData.label
                    color: parent.selected ? Theme.crust : Theme.text
                }

                MouseArea {
                    id: mouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.chosen(parent.modelData.id)
                }
            }
        }
    }
}
