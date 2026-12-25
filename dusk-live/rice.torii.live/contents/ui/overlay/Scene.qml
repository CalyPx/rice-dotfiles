import QtQuick

// Everything drawn over the Torii video. All coordinates are for a 1920x1200 picture and get scaled to the screen.
Item {
    id: scene
    property date now: new Date()
    property var bands: []          // 32 numbers, 0..1, from cava
    property bool animate: true
    property string song: ""
    property string week: ""        // e.g. "0110111", today last
    readonly property string hm: Qt.formatTime(now, "hh:mm")
    onHmChanged: if (clock.shown !== hm) turn.restart()
    property real t: 0
    property real level: 0
    property real bass: 0
    property real beat: 0
    property real treble: 0
    property var sm: new Array(32).fill(0)
    property real slowBass: 0

    FontLoader { id: hand; source: "NewTegomin.ttf" }

    function v(i) { return Qt.vector4d(sm[i], sm[i + 1], sm[i + 2], sm[i + 3]); }
    function step(dt) {
        t += dt;
        const out = new Array(32); let sum = 0;
        for (let i = 0; i < 32; i++) {
            const target = Math.min(1, bands[i] || 0), cur = sm[i];
            out[i] = cur + (target - cur) * Math.min(1, dt * (target > cur ? 26 : 7));   // quick up, soft down
            sum += out[i];
        }
        sm = out;
        const b = (out[0] + out[1] + out[2] + out[3]) / 4, avg = sum / 32;
        level += (Math.min(1, avg * 2.2) - level) * Math.min(1, dt * 4);
        bass += (b - bass) * Math.min(1, dt * 14);
        treble = (out[24] + out[26] + out[28] + out[30]) / 4;
        if (b > slowBass * 1.28 + 0.06 && beat < 0.35) beat = 1;
        slowBass += (b - slowBass) * Math.min(1, dt * 1.6);
        beat = Math.max(0, beat - dt * 3.4);
    }
    // in step with the screen while there is music, fully asleep when it's quiet
    property bool hearing: false
    property bool odd: false
    property real owed: 0
    onBandsChanged: hearing = bands.some(x => x > 0.02)
    FrameAnimation {
        running: scene.animate && scene.visible && (scene.hearing || scene.level > 0.002)
        onRunningChanged: { scene.owed = 0; scene.odd = false; }
        onTriggered: {                       // every second refresh: 82.5 a second on a 165 Hz screen
            scene.owed += Math.min(0.1, frameTime);
            scene.odd = !scene.odd;
            if (scene.odd) return;
            scene.step(scene.owed); scene.owed = 0;
        }
    }

    Item {
        id: board
        width: 1920; height: 1200
        transformOrigin: Item.TopLeft
        transform: Scale { xScale: scene.width / 1920; yScale: scene.height / 1200 }

        Image { id: maskImg; source: "mask.png"; visible: false; width: 1920; height: 1200 }

        ShaderEffect {
            anchors.fill: parent
            property real time: scene.t % 3600
            property real level: scene.level
            property real bass: scene.bass
            property real beat: scene.beat
            property real treble: scene.treble
            property vector4d b0: scene.v(0)
            property vector4d b1: scene.v(4)
            property vector4d b2: scene.v(8)
            property vector4d b3: scene.v(12)
            property vector4d b4: scene.v(16)
            property vector4d b5: scene.v(20)
            property vector4d b6: scene.v(24)
            property vector4d b7: scene.v(28)
            property variant mask: maskImg
            vertexShader: "scene.vert.qsb"
            fragmentShader: "scene.frag.qsb"
        }

        // the time, small, in the open sky beside the gate
        Item {
            id: corner
            width: 1920; height: 1200
            opacity: 0
            SequentialAnimation {
                running: true
                PauseAnimation { duration: 1500 }
                ParallelAnimation {
                    NumberAnimation { target: corner; property: "opacity"; to: 1; duration: 1600; easing.type: Easing.OutCubic }
                    NumberAnimation { target: corner; property: "y"; from: 10; to: 0; duration: 1800; easing.type: Easing.OutCubic }
                }
            }
            Text { id: clock; x: 1186; y: 466 - baselineOffset; text: shown; font.family: hand.name; font.pixelSize: 96; color: "#dcdcf2"; property string shown: ""; Component.onCompleted: shown = scene.hm }
            Text { id: coming; x: clock.x; y: clock.y; text: scene.hm; font: clock.font; color: clock.color; opacity: 0 }
            SequentialAnimation {
                id: turn
                ParallelAnimation {
                    NumberAnimation { target: clock; property: "opacity"; from: 1; to: 0; duration: 900; easing.type: Easing.InOutSine }
                    NumberAnimation { target: coming; property: "opacity"; from: 0; to: 1; duration: 700; easing.type: Easing.InOutSine }
                }
                ScriptAction { script: { clock.shown = scene.hm; clock.opacity = 1; coming.opacity = 0; } }
            }
            Text {
                x: 1190; y: 505 - baselineOffset
                text: Qt.formatDate(scene.now, "dddd d MMMM").toLowerCase()
                font.family: hand.name; font.pixelSize: 25; color: "#a9b9d8"
            }
            // song, only while something plays
            Text {
                id: songLine
                x: 1190; y: 541 - baselineOffset; width: 400
                property string held: ""
                text: held; elide: Text.ElideRight; maximumLineCount: 1; textFormat: Text.PlainText
                font.family: hand.name; font.pixelSize: 21; color: "#8fa6cb"
                opacity: scene.song !== "" ? 1 : 0
                Behavior on opacity { NumberAnimation { duration: 700 } }
                Connections { target: scene; function onSongChanged() { if (scene.song !== "") songLine.held = scene.song; } }
                Component.onCompleted: held = scene.song
            }
            // the last seven days, today on the right; lit when there was a commit
            Repeater {
                model: scene.week.length === 7 ? 7 : 0
                Rectangle {
                    required property int index
                    readonly property bool lit: scene.week[index] === "1"
                    readonly property int tall: [19, 22, 18, 21, 20, 18, 26][index]
                    x: 1452 + index * 10; y: 466 - tall
                    width: 4; height: tall
                    color: lit ? "#e3b06c" : "#1d2c52"
                    opacity: lit ? 0.95 : 0.75
                    Behavior on color { ColorAnimation { duration: 1500 } }
                }
            }
        }
    }
}
