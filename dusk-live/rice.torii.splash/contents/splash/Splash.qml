import QtQuick

// Fades the scene in from black while Plasma loads, so it runs straight into the live wallpaper.
Rectangle {
    id: root
    color: "#060b17"
    property int stage
    Image {
        anchors.fill: parent
        source: "scene.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        opacity: status === Image.Ready ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 900; easing.type: Easing.InOutSine } }
    }
}
