import Quickshell
import QtQuick
import qs.services

PickerPanel {
    id: root

    placeholder: "Search emoji"
    emptyText: Emojis.entries.length ? "No matching emoji" : "Emoji database unavailable"

    PickerHistory {
        id: history
        category: "emoji"
    }

    entries: {
        const recent = history.ids.map(id => Emojis.entries.find(entry => entry.glyph === id)).filter(Boolean);
        return recent.concat(Emojis.entries.filter(entry => !recent.includes(entry)));
    }

    matches: {
        if (!words.length)
            return entries;
        const phrase = words.join(" ");
        const exact = [], names = [], keywords = [];
        for (const entry of entries) {
            const name = entry.label.toLowerCase();
            if (name === phrase || entry.glyph === phrase)
                exact.push(entry);
            else if (name.includes(phrase))
                names.push(entry);
            else if (words.every(word => entry.key.includes(word)))
                keywords.push(entry);
        }
        return exact.concat(names, keywords);
    }

    onChosen: entry => {
        history.remember(entry.glyph);
        Quickshell.execDetached(["wl-copy", entry.glyph]);
        dismissed();
    }

    leading: Text {
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        text: parent.entry.glyph
        font.family: "Noto Color Emoji"
        font.pixelSize: 26
    }
}
