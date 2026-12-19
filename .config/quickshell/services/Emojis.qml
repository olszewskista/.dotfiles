pragma Singleton

import Quickshell
import Quickshell.Io

Singleton {
    readonly property var entries: {
        const byGlyph = new Map();
        for (const line of database.text().split("\n")) {
            if (!line)
                continue;
            const [glyph, , , label] = line.split("\t");
            // Presentation variants share a glyph but can have different keywords.
            const id = glyph.replace(/\ufe0f/g, "");
            const entry = byGlyph.get(id);
            if (entry) {
                entry.key += " " + line.toLowerCase();
                if (glyph.length > entry.glyph.length)
                    entry.glyph = glyph;
            } else {
                byGlyph.set(id, { glyph, label, key: line.toLowerCase() });
            }
        }
        return Array.from(byGlyph.values());
    }

    FileView {
        id: database
        path: "/usr/share/rofi-emoji/all_emojis.txt"
    }
}
