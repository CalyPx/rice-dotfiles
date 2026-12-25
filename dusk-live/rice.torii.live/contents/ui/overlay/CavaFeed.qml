import QtQuick
import QtWebSockets
import org.kde.plasma.plasma5support as P5Support

// Runs cava (reads what your speakers play) and turns its output into 32 numbers from 0 to 1. Nothing leaves this computer.
Item {
    id: feed
    property bool wanted: false
    property var bands: []
    property string pid: ""
    property bool busy: false
    property int failures: 0
    readonly property string tool: "'" + Qt.resolvedUrl("commandMonitor").toString().substring(7) + "'"
    readonly property string cava: `exec cava -p /dev/stdin <<-EOF
[general]
framerate=60
bars=32
autosens=1
lower_cutoff_freq=40
higher_cutoff_freq=12000
sleep_timer=5
[input]
sample_rate=44100
sample_bits=16
channels=2
[output]
channels=mono
mono_option=average
method=raw
raw_target=/dev/stdout
data_format=ascii
ascii_max_range=1000
[smoothing]
noise_reduction=60
EOF
`
    function parse(line) { return line.replace(/;\s*$/, "").split(";").map(x => (parseInt(x, 10) || 0) / 1000); }
    function start() { if (wanted && !busy) { busy = true; sh.connectSource(`${tool} ${server.url} "${cava}"`); } }
    function stop() { if (pid) sh.connectSource("kill -TERM " + pid); bands = []; }
    onWantedChanged: wanted ? later.restart() : stop()
    Component.onCompleted: if (wanted) later.restart()

    Timer { id: later; interval: 400; onTriggered: feed.start() }
    P5Support.DataSource {
        id: sh
        engine: "executable"
        onNewData: (source, data) => {
            disconnectSource(source);
            if (source.startsWith("kill")) return;
            feed.busy = false; feed.pid = ""; feed.bands = [];
            if (data["exit code"] !== 0) console.warn("torii: cava stopped:", data["stderr"]);
            if (feed.wanted && ++feed.failures < 6) { later.interval = 2000 * feed.failures; later.restart(); }
        }
    }
    WebSocketServer {
        id: server
        listen: true
        onClientConnected: socket => socket.onTextMessageReceived.connect(message => {
            if (message.startsWith("PID:")) { feed.pid = message.split(" ")[1]; if (!feed.wanted) feed.stop(); return; }
            if (message.startsWith("ERROR:")) { console.warn("torii: cava:", message); return; }
            feed.failures = 0; feed.bands = feed.parse(message);
        })
    }
}
