import QtQuick
import org.kde.plasma.plasma5support as P5Support

Item {
    property string week: ""
    readonly property string cmd: "sh '" + Qt.resolvedUrl("commits.sh").toString().substring(7) + "'"
    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (source, data) => { disconnectSource(source); const w = (data["stdout"] || "").trim(); if (/^[01]{7}$/.test(w)) week = w; }
    }
    Timer { interval: 180000; running: true; repeat: true; triggeredOnStart: true; onTriggered: sh.connectSource(cmd) }
}
