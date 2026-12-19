pragma Singleton

import Quickshell
import Quickshell.Services.Pipewire
import QtQuick
import qs

Singleton {
    id: root

    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool muted: sink?.audio?.muted ?? false
    readonly property bool micMuted: source?.audio?.muted ?? false
    readonly property real volume: sink?.audio?.volume ?? 0
    readonly property int percent: Math.round(volume * 100)
    readonly property bool headphones: {
        const props = sink?.properties ?? {};
        const hint = `${props["device.form-factor"] ?? ""} ${props["device.icon-name"] ?? ""} ${sink?.name ?? ""}`;
        return /head(phone|set)|bluez/i.test(hint);
    }
    readonly property string icon: muted ? Icons.volumeMute : headphones ? Icons.headphones : volume > 0.66 ? Icons.volumeHigh : volume > 0.33 ? Icons.volumeMedium : Icons.volumeLow

    PwObjectTracker {
        objects: [root.sink, root.source]
    }

    function change(steps: int): void {
        if (sink?.audio)
            sink.audio.volume = Math.max(0, Math.min(100, percent + steps * 5)) / 100;
    }

    function toggleMute(): void {
        if (sink?.audio)
            sink.audio.muted = !muted;
    }
}
