import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import QtQuick
import qs

PanelWindow {
    id: root

    signal dismissed()
    signal fadeOutFinished()
    signal chosen(var entry, int modifiers)

    property bool closing: false
    required property string placeholder
    required property Component leading
    property string emptyText: "No matching entries"
    property bool loading: false
    property var entries: []
    property int columns: 1
    property int rowHeight: Theme.barHeight + 16
    property int maxRows: 9
    property Component previewComponent: null
    property int previewDelay: 400
    readonly property int inset: 8
    property int labelOffset: 62
    property bool referenceOnly: false
    readonly property bool gallery: columns > 1
    property alias query: search.text
    property string prefix: ""
    property string hint: ""
    property color modeColor: Theme.icon
    property bool confirming: false
    signal cancelConfirmation()
    readonly property var words: query.toLowerCase().trim().split(/\s+/).filter(Boolean)
    property var matches: words.length ? entries.filter(entry => words.every(word => entry.key.includes(word))) : entries
    readonly property var currentEntry: list.currentItem?.modelData ?? null
    readonly property bool truncated: list.currentItem?.truncated ?? false
    readonly property real previewWidth: Math.max(0, width - frame.x - 12)

    screen: Quickshell.screens.find(s => s.name === Hyprland.focusedMonitor?.name) ?? Quickshell.screens[0]
    anchors {
        top: true
        bottom: true
        left: true
        right: true
    }
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "quickshell:picker"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: closing ? WlrKeyboardFocus.None : WlrKeyboardFocus.Exclusive
    mask: closing ? emptyRegion : null
    Region { id: emptyRegion }
    color: "transparent"

    // Fade the live surface so Hyprland keeps blurring the window underneath.
    contentItem.enabled: !closing
    contentItem.opacity: 0
    Component.onCompleted: fade.start()
    onDismissed: {
        if (closing)
            return;
        closing = true;
        fade.stop();
        fade.to = 0;
        fade.start();
    }

    NumberAnimation {
        id: fade
        target: root.contentItem
        property: "opacity"
        to: 1
        duration: Theme.animFast
        easing.type: Easing.OutCubic
        onFinished: {
            if (root.closing)
                root.fadeOutFinished();
        }
    }

    function move(step: int): void {
        if (!list.count)
            return;
        list.currentIndex = (list.currentIndex + step + list.count) % list.count;
    }

    function moveRow(step: int): void {
        if (!list.count)
            return;
        const rows = Math.ceil(list.count / columns);
        const row = (Math.floor(list.currentIndex / columns) + step + rows) % rows;
        list.currentIndex = Math.min(list.count - 1, row * columns + list.currentIndex % columns);
    }

    // Prefer exact names and prefixes, then keywords, then initials or skipped letters.
    function score(entry: var, word: string): int {
        const name = entry.name;
        if (name === word)
            return 120;
        if (name.startsWith(word))
            return 100;
        if (name.includes(word))
            return 80;
        if (entry.key.includes(word))
            return 60;
        let previous = -1;
        let gaps = 0;
        for (const letter of word) {
            const index = name.indexOf(letter, previous + 1);
            if (index < 0)
                return -1;
            gaps += index - previous - 1;
            previous = index;
        }
        return Math.max(1, 40 - gaps);
    }

    MouseArea {
        anchors.fill: parent
        onClicked: root.dismissed()
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: root.referenceOnly ? Math.min(648, parent.width - 32) : Math.min(600, parent.width * 0.56)
        height: list.y + list.height + root.inset + footer.height
        color: Theme.popup
        radius: Theme.radius + 2
        border.color: Theme.popupBorder

        MouseArea {
            anchors.fill: parent
        }

        StyledText {
            x: root.inset
            width: root.labelOffset
            height: search.height
            horizontalAlignment: Text.AlignHCenter
            text: root.prefix || Icons.search
            font.pixelSize: Theme.iconSize + 6
            color: root.modeColor
        }

        StyledText {
            id: position
            anchors.right: parent.right
            anchors.rightMargin: 20
            height: search.height
            color: Theme.subtext0
            font.weight: Font.Medium
            text: list.count ? `${list.currentIndex + 1} / ${list.count}` : ""
        }

        TextInput {
            id: search
            x: root.inset + root.labelOffset
            width: position.x - x - 16
            height: 56
            verticalAlignment: TextInput.AlignVCenter
            font.family: Theme.fontFamily
            font.pixelSize: Theme.fontSize + 4
            font.weight: Font.Medium
            color: Theme.text
            selectionColor: Theme.accent
            selectedTextColor: Theme.crust
            clip: true
            focus: true
            readOnly: root.confirming
            selectByMouse: true

            function moveCursor(step: int): void {
                if (selectedText) {
                    cursorPosition = step > 0 ? selectionEnd : selectionStart;
                    return;
                }
                // Use Qt's cursor stops so a step never splits an emoji.
                for (let i = cursorPosition + step; i >= 0 && i <= length; i += step) {
                    const next = positionAt(positionToRectangle(i).x);
                    if (next !== cursorPosition) {
                        cursorPosition = next;
                        return;
                    }
                }
            }

            Keys.onEscapePressed: root.confirming ? root.cancelConfirmation() : root.dismissed()
            Keys.onDownPressed: root.moveRow(1)
            Keys.onUpPressed: root.moveRow(-1)
            Keys.onTabPressed: root.move(1)
            Keys.onBacktabPressed: root.move(-1)

            Keys.onPressed: event => {
                if (inputMethodComposing)
                    return;
                if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                    if (!event.isAutoRepeat && !root.referenceOnly && root.currentEntry)
                        root.chosen(root.currentEntry, event.modifiers);
                } else if (event.key === Qt.Key_Backspace && !text.trim() && root.prefix) {
                    if (root.confirming)
                        root.cancelConfirmation();
                    else {
                        clear();
                        root.prefix = "";
                    }
                } else if (root.gallery && (event.key === Qt.Key_Left || event.key === Qt.Key_Right)) {
                    root.move(event.key === Qt.Key_Right ? 1 : -1);
                } else if (preview.item?.scroll && (event.key === Qt.Key_PageDown || event.key === Qt.Key_PageUp)) {
                    preview.item.scroll(event.key === Qt.Key_PageDown ? 1 : -1);
                } else if (event.modifiers !== Qt.ControlModifier) {
                    return;
                } else if (event.key === Qt.Key_J || event.key === Qt.Key_K) {
                    root.moveRow(event.key === Qt.Key_J ? 1 : -1);
                } else if (event.key === Qt.Key_H || event.key === Qt.Key_L) {
                    const step = event.key === Qt.Key_L ? 1 : -1;
                    if (root.gallery)
                        root.move(step);
                    else
                        search.moveCursor(step);
                } else if (event.key === Qt.Key_N || event.key === Qt.Key_P) {
                    root.move(event.key === Qt.Key_N ? 1 : -1);
                } else if (event.key === Qt.Key_D || event.key === Qt.Key_U) {
                    const halfPage = Math.max(1, Math.floor(list.height / root.rowHeight / 2)) * root.columns;
                    const target = list.currentIndex + (event.key === Qt.Key_D ? halfPage : -halfPage);
                    list.currentIndex = Math.min(list.count - 1, Math.max(0, target));
                } else {
                    return;
                }
                event.accepted = true;
            }

            Text {
                visible: !search.text && !search.preeditText
                anchors.verticalCenter: parent.verticalCenter
                text: root.placeholder
                font: search.font
                color: root.confirming ? Theme.critical : Theme.subtext0
            }
        }

        Rectangle {
            y: search.height
            x: root.inset * 2
            width: parent.width - x * 2
            height: 1
            color: Theme.popupBorder
        }

        GridView {
            id: list
            property point lastPointer: Qt.point(-1, -1)

            x: root.inset
            y: search.height + root.inset
            width: parent.width - 2 * x
            cellWidth: Math.floor(width / root.columns)
            cellHeight: root.rowHeight
            height: Math.max(1, Math.min(root.maxRows, Math.ceil(count / root.columns), Math.floor((root.height - 100 - footer.height) / cellHeight))) * cellHeight
            model: root.matches
            clip: true
            cacheBuffer: 0
            boundsBehavior: Flickable.StopAtBounds
            highlightMoveDuration: 0
            onModelChanged: currentIndex = model.length ? 0 : -1
            onCurrentItemChanged: {
                preview.sourceComponent = null;
                delay.stop();
                if (currentItem)
                    delay.start();
            }

            StyledText {
                anchors.centerIn: parent
                visible: !list.count && !root.loading
                text: root.emptyText
                color: Theme.subtext0
                font.pixelSize: Theme.fontSize + 1
            }

            delegate: Rectangle {
                id: row
                required property var modelData
                required property int index
                readonly property bool selected: GridView.isCurrentItem
                readonly property bool truncated: label.truncated

                width: list.cellWidth
                height: list.cellHeight
                radius: Theme.innerRadius
                color: selected ? Theme.hover : "transparent"
                border.color: selected ? Theme.pillBorder : "transparent"

                Loader {
                    readonly property var entry: row.modelData
                    readonly property bool startsGroup: root.referenceOnly && (row.index === 0
                        || row.index === Math.round((list.contentY - list.originY) / list.cellHeight)
                        || entry.category !== root.matches[row.index - 1]?.category)
                    x: root.gallery ? root.inset : 0
                    y: root.gallery ? root.inset : 0
                    width: root.gallery ? parent.width - 2 * x : root.labelOffset
                    height: root.gallery ? parent.height - 44 : parent.height
                    sourceComponent: root.leading
                }

                StyledText {
                    id: label
                    x: root.gallery ? 12 : root.labelOffset
                    y: (root.gallery ? parent.height - 18 : parent.height / 2) - height / 2
                    width: detail.x - x - 12
                    text: row.modelData.label
                    textFormat: Text.PlainText
                    elide: Text.ElideRight
                    font.pixelSize: Theme.fontSize + (root.gallery ? 0 : 2)
                    font.weight: row.selected ? Font.DemiBold : Font.Medium
                }

                StyledText {
                    id: detail
                    anchors.right: enterKey.left
                    anchors.rightMargin: enterKey.visible ? 14 : root.referenceOnly ? 6 : 0
                    anchors.verticalCenter: label.verticalCenter
                    text: row.modelData.detail ?? ""
                    textFormat: Text.PlainText
                    font.weight: Font.Medium
                    color: root.referenceOnly ? (row.selected ? Theme.blue : Theme.subtext1) : Theme.subtext0
                }

                Rectangle {
                    id: enterKey
                    anchors.right: parent.right
                    anchors.rightMargin: 12
                    anchors.verticalCenter: label.verticalCenter
                    width: visible ? 34 : 0
                    height: Theme.barHeight - 6
                    visible: row.selected && !root.referenceOnly
                    radius: Theme.innerRadius
                    color: Theme.accent

                    StyledText {
                        anchors.centerIn: parent
                        text: Icons.enter
                        font.pixelSize: Theme.iconSize + 1
                        color: Theme.crust
                    }
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: root.referenceOnly ? Qt.ArrowCursor : Qt.PointingHandCursor
                    onPositionChanged: mouse => {
                        // Filtering can move a new row under a stationary pointer.
                        const pos = mapToItem(null, mouse.x, mouse.y);
                        if (list.lastPointer.x >= 0 && (pos.x !== list.lastPointer.x || pos.y !== list.lastPointer.y))
                            list.currentIndex = row.index;
                        list.lastPointer = pos;
                    }
                    onClicked: mouse => {
                        if (root.referenceOnly)
                            list.currentIndex = row.index;
                        else
                            root.chosen(row.modelData, mouse.modifiers);
                    }
                }
            }
        }

        StyledText {
            id: footer
            x: root.inset * 2
            y: list.y + list.height
            width: parent.width - x * 2
            height: root.hint ? 32 : 0
            visible: height > 0
            horizontalAlignment: Text.AlignHCenter
            textFormat: Text.PlainText
            text: root.hint
            color: Theme.subtext1
            font.weight: Font.Medium
            elide: Text.ElideRight
        }
    }

    Timer {
        id: delay
        interval: root.previewDelay
        onTriggered: preview.sourceComponent = root.previewComponent
    }

    Rectangle {
        id: frame
        x: panel.x + panel.width + Theme.pillSpacing * 2
        width: preview.width
        height: preview.height
        readonly property real rowY: list.currentItem ? list.currentItem.y - list.contentY : -root.rowHeight
        visible: rowY > -root.rowHeight && rowY < list.height
        y: Math.max(12, Math.min(root.height - height - 12, panel.y + list.y + rowY + root.rowHeight / 2 - height / 2))
        radius: Theme.radius + 2
        color: Theme.popup
        border.color: Theme.popupBorder
        opacity: preview.item?.ready ? 1 : 0
        Behavior on opacity {
            NumberAnimation { duration: Theme.animFast }
        }
        transform: Translate {
            x: (frame.opacity - 1) * Theme.pillSpacing
        }

        Loader {
            id: preview
        }
    }
}
