//@ pragma UseQApplication

import Quickshell
import Quickshell.Io
import QtQuick
import qs.bar
import qs.components
import qs.services

ShellRoot {
    id: root

    property bool barVisible: true

    LogoutMenu {}
    Osd {}
    ResizeIndicator {}
    BatteryAlerts {}

    LazyLoader {
        id: picker

        function toggle(view: Component): void {
            if (active && component === view && !item.closing) {
                item.dismissed();
                return;
            }
            active = false;
            component = view;
            active = true;
        }
    }

    Component {
        id: apps
        AppPicker {
            barVisible: root.barVisible
            onToggleBar: root.barVisible = !root.barVisible
            onFadeOutFinished: {
                if (openWallpaper)
                    picker.toggle(wallpaper);
                else
                    picker.active = false;
            }
        }
    }

    Component {
        id: shortcuts
        ShortcutPicker { onFadeOutFinished: picker.active = false }
    }

    Component {
        id: clipboard
        ClipboardPicker { onFadeOutFinished: picker.active = false }
    }

    Component {
        id: emoji
        EmojiPicker { onFadeOutFinished: picker.active = false }
    }

    Component {
        id: wallpaper
        WallpaperPicker { onFadeOutFinished: picker.active = false }
    }

    IpcHandler {
        target: "apps"

        function toggle(): void {
            picker.toggle(apps);
        }
    }

    IpcHandler {
        target: "shortcuts"

        function toggle(): void {
            picker.toggle(shortcuts);
        }
    }

    IpcHandler {
        target: "spotify"

        function toggle(): void {
            Spotify.toggleWindow();
        }
    }

    IpcHandler {
        target: "clipboard"

        function toggle(): void {
            picker.toggle(clipboard);
        }
    }

    IpcHandler {
        target: "emoji"

        function toggle(): void {
            picker.toggle(emoji);
        }
    }

    IpcHandler {
        target: "wallpaper"

        function toggle(): void {
            picker.toggle(wallpaper);
        }
    }

    // `qs ipc call bar toggle`, e.g. bound to the old waybar toggle key.
    IpcHandler {
        target: "bar"

        function toggle(): void {
            root.barVisible = !root.barVisible;
        }

        function show(): void {
            root.barVisible = true;
        }

        function hide(): void {
            root.barVisible = false;
        }
    }

    Variants {
        model: Quickshell.screens

        Bar {
            visible: root.barVisible
        }
    }
}
