import QtQuick
import org.kde.plasma.private.mpris as Mpris

// What is playing right now, from the same source as KDE's media controls.
Item {
    readonly property string line: {
        const p = mpris.currentPlayer;
        if (!p || p.playbackStatus !== Mpris.PlaybackStatus.Playing || !p.track) return "";
        return p.artist ? p.track + ", " + p.artist : p.track;
    }
    Mpris.Mpris2Model { id: mpris }
}
