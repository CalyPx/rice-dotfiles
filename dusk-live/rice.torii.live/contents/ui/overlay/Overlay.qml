import QtQuick

// Clock and music scene on top of the video. Each part loads separately, so if one is missing the rest still works.
Item {
    id: overlay
    property bool playing: true
    Scene {
        id: scene
        anchors.fill: parent
        animate: overlay.playing
        song: song.item ? song.item.line : ""
        week: commits.item ? commits.item.week : ""
        bands: feed.item ? feed.item.bands : []
    }
    Loader { id: feed; active: false; source: "CavaFeed.qml"; onLoaded: item.wanted = Qt.binding(() => overlay.playing) }
    Loader { id: song; source: "Song.qml" }
    Loader { id: commits; source: "Commits.qml" }
    Timer { interval: 4000; running: true; onTriggered: feed.active = true }     // start listening once login has settled
    Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: scene.now = new Date() }
}
