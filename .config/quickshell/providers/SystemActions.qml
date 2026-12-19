import Quickshell
import Quickshell.Hyprland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import QtQuick
import qs
import qs.services

QtObject {
    id: root

    required property bool active
    required property bool barVisible
    signal toggleBar()
    signal showWallpaper()

    onActiveChanged: {
        if (active)
            Charging.refresh();
    }

    function command(label, glyph, keywords, run, detail = "", confirm = false) {
        return { label, glyph, run, detail, confirm, name: label.toLowerCase(), key: keywords };
    }

    readonly property var entries: {
        if (!active)
            return [];
        const exec = args => Quickshell.execDetached(args);
        const dispatch = lua => exec(["hyprctl", "eval", lua]);
        const onOff = enabled => enabled ? "On" : "Off";
        const panel = Hyprland.monitors.values.some(m => m.name === "eDP-1");
        const actions = [
            command("Lock session", Icons.lock, "screen", () => exec(["loginctl", "lock-session"])),
            command("Toggle caffeine", Icons.coffee, "idle inhibit keep awake", () => Caffeine.enabled = !Caffeine.enabled, onOff(Caffeine.enabled)),
            command("Toggle Quickshell bar", Icons.textLines, "panel", () => root.toggleBar(), onOff(barVisible)),
            command("Toggle dropdown terminal", Icons.terminal, "kitty", () => dispatch("hl.dispatch(hl.dsp.workspace.toggle_special('dropdown'))")),
            command("Choose wallpaper", Icons.image, "background", () => root.showWallpaper()),
            command("Toggle laptop screen", Icons.monitor, "display panel monitor", () => dispatch("require('config.monitor').toggleLaptopScreen()"), onOff(panel)),
            command("Reload Hyprland", Icons.refresh, "config", () => exec(["hyprctl", "reload", "config-only"])),
            command("Reload Quickshell", Icons.refresh, "config", () => Quickshell.reload(false)),
            command("Sync graphite theme", Icons.palette, "colors palette", () => exec(["python3", Quickshell.env("HOME") + "/.config/hypr/scripts/sync-theme.py", "--apply"]))
        ];

        if (Sound.sink?.audio)
            actions.push(command("Toggle audio mute", Sound.icon, "sound volume speaker", () => Sound.toggleMute(), Sound.muted ? "Muted" : `${Sound.percent}%`));
        if (Sound.source?.audio)
            actions.push(command("Toggle microphone mute", Icons.microphone, "mic recording", () => Sound.source.audio.muted = !Sound.micMuted, Sound.micMuted ? "Muted" : "On"));

        for (const node of Pipewire.nodes.values) {
            if (!node.audio || node.isStream)
                continue;
            const output = node.isSink;
            const label = `Audio ${output ? "output" : "input"}: ${node.description || node.name}`;
            actions.push(command(label, output ? Icons.volumeHigh : Icons.microphone, output ? "sink playback" : "source recording", () => {
                if (output)
                    Pipewire.preferredDefaultAudioSink = node;
                else
                    Pipewire.preferredDefaultAudioSource = node;
            }, node === (output ? Sound.sink : Sound.source) ? "Current" : ""));
        }

        for (const profile of Battery.profiles) {
            actions.push(command(`Switch to ${profile.label}`, Icons.plug, "power profile",
                () => PowerProfiles.profile = profile.id, PowerProfiles.profile === profile.id ? "Current" : ""));
        }
        for (const mode of Charging.supported) {
            const conservation = mode.id === "Long Life";
            actions.push(command(conservation ? "Enable battery conservation" : `Use ${mode.label.toLowerCase()} charging`,
                Icons.batteryCharging, "lenovo charging mode battery " + (conservation ? "long life limit" : ""),
                () => Charging.select(mode.id), Charging.current === mode.id ? "Current" : ""));
        }

        return actions.concat([
            command("Suspend", Icons.sleep, "session sleep", () => exec(["systemctl", "suspend"]), "Confirm", true),
            command("Log out", Icons.logout, "session logout exit", () => dispatch("hl.dispatch(hl.dsp.exit())"), "Confirm", true),
            command("Reboot", Icons.restart, "session restart", () => exec(["systemctl", "reboot"]), "Confirm", true),
            command("Power off", Icons.power, "session shutdown shut down", () => exec(["systemctl", "poweroff"]), "Confirm", true)
        ]);
    }
}
