import QtQuick
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

PlasmoidItem {
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground
    preferredRepresentation: fullRepresentation
    fullRepresentation: Item {
        implicitWidth: 640
        implicitHeight: 300
        ClockFace {
            id: face
            anchors.fill: parent
            stats: stats.item ? stats.item.line : ""
        }
        // loaded separately: if the sensors module is missing, the clock still works
        Loader { id: stats; source: "Stats.qml" }
        Timer { interval: 1000; running: true; repeat: true; triggeredOnStart: true; onTriggered: face.now = new Date() }
    }
}
