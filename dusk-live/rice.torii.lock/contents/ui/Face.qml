import QtQuick

// Same scene, clock and place as the desktop. A still picture on purpose: nothing here can stall the password screen.
Item {
    id: face
    property date now: new Date()
    FontLoader { id: hand; source: "NewTegomin.ttf" }
    Rectangle { anchors.fill: parent; color: "#060b17" }
    Image { anchors.fill: parent; source: "scene.jpg"; fillMode: Image.PreserveAspectCrop }
    Item {
        width: 1920; height: 1200
        transformOrigin: Item.TopLeft
        transform: Scale { xScale: face.width / 1920; yScale: face.height / 1200 }
        Text { x: 1186; y: 466 - baselineOffset; text: Qt.formatTime(face.now, "hh:mm"); font.family: hand.name; font.pixelSize: 96; color: "#dcdcf2" }
        Text { x: 1190; y: 505 - baselineOffset; text: Qt.formatDate(face.now, "dddd d MMMM").toLowerCase(); font.family: hand.name; font.pixelSize: 25; color: "#a9b9d8" }
    }
    Timer { interval: 1000; running: true; repeat: true; onTriggered: face.now = new Date() }
}
