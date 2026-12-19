import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import QtQuick
import qs

PickerPanel {
    id: root

    placeholder: "Search clipboard"
    loading: history.running
    emptyText: entries.length ? "No matching entries" : "Clipboard history is empty"
    onChosen: entry => copy(entry)

    // cliphist can shorten the label before Qt elides it to fit the row.
    previewComponent: currentEntry?.format ? imagePreview : truncated || currentEntry?.label.endsWith("\u2026") ? textPreview : null

    function parse(line: string): var {
        const tab = line.indexOf("\t");
        const id = line.slice(0, tab);
        if (tab < 1 || !/^\d+$/.test(id))
            return null;
        const text = line.slice(tab + 1);
        const image = /^\[\[ binary data (.+) (png|jpeg|gif|bmp|tiff|webp) (\d+)x(\d+) \]\]$/.exec(text);
        if (!image)
            return {id, label: text, key: text.toLowerCase()};
        const [, size, format, w, h] = image;
        return {
            id, format, detail: size,
            label: `${format.toUpperCase()}   ${w} \u00d7 ${h}`,
            key: `image ${format} ${w}x${h} ${size.toLowerCase()}`
        };
    }

    function copy(entry: var): void {
        if (!entry)
            return;
        Quickshell.execDetached(["sh", "-c", 'cliphist decode "$1" | wl-copy', "clipboard", entry.id]);
        dismissed();
    }

    Process {
        id: history
        command: ["cliphist", "list"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: root.entries = text.split("\n").map(line => root.parse(line)).filter(Boolean)
        }
    }

    // Only visible delegates and the paused selection request pixels. No thumbnail files.
    component ClipImage: ClippingRectangle {
        id: picture
        required property var entry
        required property string bounds
        readonly property bool ready: pixels.status === Image.Ready
        property alias fillMode: pixels.fillMode

        implicitWidth: pixels.implicitWidth
        implicitHeight: pixels.implicitHeight
        radius: Theme.innerRadius
        color: Theme.surface0

        Image {
            id: pixels
            // Software rendering cannot draw the rounded mask's shader.
            parent: picture.GraphicsInfo.api === GraphicsInfo.Software ? picture : picture.contentItem
            anchors.fill: parent
            cache: false
            fillMode: Image.PreserveAspectFit
            asynchronous: true
        }

        Process {
            running: true
            command: ["sh", "-c", 'cliphist decode "$1" | magick -limit thread 1 "$2:-[0]" -thumbnail "$3" -strip png:- | base64 -w0',
                "thumbnail", picture.entry.id, picture.entry.format, picture.bounds]
            stdout: StdioCollector {
                onStreamFinished: {
                    if (text.length)
                        pixels.source = "data:image/png;base64," + text;
                }
            }
        }
    }

    leading: Item {
        id: icon
        readonly property var entry: parent.entry

        StyledText {
            readonly property bool link: /^https?:\/\//i.test(icon.entry.label)
            readonly property bool path: /^(~?\/|file:\/\/)/.test(icon.entry.label)
            visible: !icon.entry.format
            width: root.labelOffset
            height: parent.height
            horizontalAlignment: Text.AlignHCenter
            text: link ? Icons.link : path ? Icons.folder : Icons.textLines
            color: link ? Theme.sky : path ? Theme.yellow : Theme.subtext0
            font.pixelSize: Theme.iconSize + 3
        }

        Loader {
            x: (root.labelOffset - width) / 2
            anchors.verticalCenter: parent.verticalCenter
            width: 42
            height: 30
            active: !!icon.entry.format
            sourceComponent: ClipImage {
                entry: icon.entry
                bounds: "104x80"
                fillMode: Image.PreserveAspectCrop
                radius: Theme.innerRadius - 2
            }
        }
    }

    Component {
        id: textPreview

        Item {
            width: Math.min(496, root.previewWidth)
            height: viewport.height + 32
            readonly property bool ready: body.text.length > 0

            function scroll(direction: int): void {
                const distance = direction * (viewport.height - 24);
                viewport.contentY = Math.max(0, Math.min(viewport.contentHeight - viewport.height, viewport.contentY + distance));
            }

            Process {
                running: true
                command: ["cliphist", "decode", root.currentEntry.id]
                stdout: StdioCollector {
                    onStreamFinished: body.text = text
                }
            }

            Flickable {
                id: viewport
                anchors.centerIn: parent
                width: parent.width - 32
                height: Math.min(contentHeight, 434, root.height - 56)
                contentWidth: width
                contentHeight: body.implicitHeight
                boundsBehavior: Flickable.StopAtBounds
                clip: true

                StyledText {
                    id: body
                    width: viewport.width
                    textFormat: Text.PlainText
                    wrapMode: Text.Wrap
                    font.pixelSize: Theme.fontSize + 2
                    font.weight: Font.Normal
                    lineHeight: 1.25
                }
            }

            Rectangle {
                visible: viewport.contentHeight > viewport.height
                x: parent.width - 9
                y: viewport.y + viewport.visibleArea.yPosition * viewport.height
                width: 3
                height: viewport.visibleArea.heightRatio * viewport.height
                radius: 2
                color: Theme.subtext0
            }
        }
    }

    Component {
        id: imagePreview

        Item {
            width: image.width + 16
            height: image.height + 16
            readonly property bool ready: image.ready

            ClipImage {
                id: image
                entry: root.currentEntry
                bounds: "960x900"
                anchors.centerIn: parent
                readonly property real fit: Math.min(0.5, (root.previewWidth - 16) / Math.max(1, implicitWidth),
                    (root.height - 48) / Math.max(1, implicitHeight))
                width: implicitWidth * fit
                height: implicitHeight * fit
            }
        }
    }
}
