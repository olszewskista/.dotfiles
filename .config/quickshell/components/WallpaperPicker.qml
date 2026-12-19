import Quickshell
import Quickshell.Widgets
import Qt.labs.folderlistmodel
import QtQuick
import qs

PickerPanel {
    id: root

    placeholder: "Search wallpapers"
    columns: 3
    maxRows: 3
    rowHeight: 144
    previewDelay: 180
    loading: files.status === FolderListModel.Loading
    emptyText: files.count ? "No matching wallpapers" : "No images in ~/wallpapers"

    FolderListModel {
        id: files
        folder: "file://" + Quickshell.env("HOME") + "/wallpapers"
        showDirs: false
        showOnlyReadable: true
        caseSensitive: false
        sortCaseSensitive: false
        nameFilters: ["*.jpg", "*.jpeg", "*.png", "*.webp", "*.gif"]
    }

    entries: {
        const results = [];
        for (let i = 0; i < files.count; i++) {
            const name = files.get(i, "fileName");
            results.push({
                label: name.replace(/\.[^.]+$/, "").replace(/[_-]+/g, " "),
                key: name.toLowerCase(),
                path: files.get(i, "filePath"),
                url: files.get(i, "fileUrl")
            });
        }
        return results;
    }

    onChosen: entry => {
        Quickshell.execDetached(["awww", "img", "--transition-type", "any", "--transition-fps", "120", "--transition-duration", "1.2", entry.path]);
        dismissed();
    }

    leading: ClippingRectangle {
        id: tile
        readonly property var entry: parent.entry
        radius: Theme.innerRadius
        color: Theme.surface0

        Image {
            parent: tile.GraphicsInfo.api === GraphicsInfo.Software ? tile : tile.contentItem
            anchors.fill: parent
            asynchronous: true
            source: tile.entry.url
            sourceSize: Qt.size(384, 224)
            fillMode: Image.PreserveAspectCrop
        }
    }

    previewComponent: Item {
        readonly property bool ready: picture.status === Image.Ready
        width: picture.width + 16
        height: picture.height + 16

        Image {
            id: picture
            anchors.centerIn: parent
            asynchronous: true
            source: root.currentEntry?.url ?? ""
            sourceSize: Qt.size(1024, 1024)
            readonly property real fit: Math.min(1, (root.previewWidth - 16) / Math.max(1, implicitWidth),
                (root.height - 48) / Math.max(1, implicitHeight))
            width: implicitWidth * fit
            height: implicitHeight * fit
        }
    }
}
