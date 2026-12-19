import Quickshell
import Quickshell.Io

FileView {
    required property string category
    readonly property var ids: text().split("\n").filter(Boolean)

    path: Quickshell.statePath(category + "-recent")
    printErrors: false
    blockLoading: true
    blockWrites: true

    function remember(id: string): void {
        setText([id, ...ids.filter(previous => previous !== id)].slice(0, 25).join("\n"));
    }
}
