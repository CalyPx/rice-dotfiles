import QtQuick

// Plain QtQuick clock face: time, a lantern-coloured seconds line, day and date, small system readout.
Item {
    id: face
    property date now: new Date()
    property string stats: ""
    property color ink: "#f2f4f8"
    property color soft: "#c9d6e2"
    property color lantern: "#f0c274"
    implicitWidth: 640
    implicitHeight: 300

    // soft shade so the text stays readable when bright clouds pass behind it
    component Txt: Text {
        color: face.ink
        font.family: "Inter"
        style: Text.Raised
        styleColor: "#50060d18"
        renderType: Text.QtRendering
    }

    // one digit; the new number slides in from below when it changes
    component Digit: Item {
        id: slot
        property string value: "0"
        property string shown: value
        width: metrics.advanceWidth
        height: 170
        clip: true
        TextMetrics { id: metrics; font: cur.font; text: "0" }
        Txt { id: cur; text: slot.shown; font.pixelSize: 168; font.weight: Font.Light; font.features: { "tnum": 1 }; anchors.horizontalCenter: parent.horizontalCenter; y: -18 }
        Txt { id: next; text: slot.value; font: cur.font; opacity: 0; anchors.horizontalCenter: parent.horizontalCenter; y: 60 }
        onValueChanged: if (shown !== value) roll.restart()
        SequentialAnimation {
            id: roll
            ParallelAnimation {
                NumberAnimation { target: cur; property: "y"; from: -18; to: -96; duration: 480; easing.type: Easing.InOutCubic }
                NumberAnimation { target: cur; property: "opacity"; from: 1; to: 0; duration: 380 }
                NumberAnimation { target: next; property: "y"; from: 60; to: -18; duration: 480; easing.type: Easing.InOutCubic }
                NumberAnimation { target: next; property: "opacity"; from: 0; to: 1; duration: 480 }
            }
            ScriptAction { script: { slot.shown = slot.value; cur.y = -18; cur.opacity = 1; next.opacity = 0; } }
        }
    }

    readonly property string hhmm: Qt.formatTime(now, "hhmm")

    Column {
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: 10
        Row {
            anchors.right: parent.right
            Digit { value: face.hhmm[0] }
            Digit { value: face.hhmm[1] }
            Item {
                width: 50; height: 170
                Repeater {
                    model: [66, 112]
                    Rectangle { required property int modelData; x: 20; y: modelData; width: 11; height: 11; radius: 5.5; color: face.lantern }
                }
            }
            Digit { value: face.hhmm[2] }
            Digit { value: face.hhmm[3] }
        }
        // fills up once a minute
        Rectangle {
            anchors.right: parent.right
            width: 460; height: 3; radius: 1.5; color: "#40ffffff"
            Rectangle {
                height: parent.height; radius: 1.5; color: face.lantern
                width: parent.width * (face.now.getSeconds() + 1) / 60
                Behavior on width { NumberAnimation { duration: 350; easing.type: Easing.OutCubic } }
            }
        }
        Txt { anchors.right: parent.right; text: Qt.formatDate(face.now, "dddd, d MMMM"); font.pixelSize: 30; font.weight: Font.Medium }
        Txt { anchors.right: parent.right; visible: text !== ""; text: face.stats; color: face.soft; font.pixelSize: 17; font.features: { "tnum": 1 } }
    }
}
