import Quickshell
import QtQuick
import QtQuick.Layouts
import Quickshell.Io
import Quickshell.Services.Pipewire
import Quickshell.Hyprland
import Quickshell.Bluetooth
import Quickshell.Networking
import qs.Colors 1.0

PanelWindow {
    id: bar

    // These windows are owned by the ShellRoot and passed in by shell.qml.
    property var audioManagerWindow
    property var bluetoothManagerWindow
    property var networkManagerWindow
    property var notificationManagerWindow
    property var controlCenterWindow
    property var launcherWindow
    property var notificationService

    anchors {
        top: true
        left: true
        right: true
    }

    implicitHeight: 36
    color: Colors.bg
    exclusiveZone: implicitHeight

    // Palette
    readonly property color bg: Colors.bg
    readonly property color mutedBg: Colors.surfaceAlt
    readonly property color accent: Colors.accent
    readonly property color textColor: Colors.text
    readonly property color muted: Colors.muted

    // Font and Size
    readonly property string globalFont: "Iosevka NFP"
    readonly property string japaneseFont: "Noto Sans CJK JP"
    readonly property int globalSize: 15

    // Processes
    Process { id: calenderOpen }
    Process { id: fileManagerOpen }
    Process {
        id: kotofetchProc
        command: ["kotofetch"]
        stdout: SplitParser {
            onRead: (line) => { bar.kotofetchOutput += line + "\n" }
        }
        onExited: (code, status) => { kotofetchHold.start() }
    }
property string kotofetchOutput: ""
property string workspaceNumber: "1"
property var visBars: []
    property string mediaTitle: ""
    property string mediaTitleText: "No media playing"
    property string mediaArtistText: ""
    property string mediaStatusText: ""
    property string mediaArtUrl: ""

    property var mediaPlayers: []
    property string _currentPlayer: ""
    property string _mediaPlayersHash: ""
    property var _pendingPlayers: []

    readonly property bool mediaPlaying: mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing")

    onMediaPlayersChanged: {
        if (!mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing") && mediaPopup.visible)
            mediaPopup.visible = false
    }

    Process {
        id: mediaTitleProc
        command: ["sh", "-c", "for p in $(playerctl -l 2>/dev/null); do echo \"===PLAYER:$p===\"; playerctl -p \"$p\" metadata --format \"{{title}}|{{artist}}|{{status}}|{{mpris:artUrl}}|{{position}}|{{mpris:length}}\" 2>/dev/null; done"]
        running: false
        stdout: SplitParser {
            onRead: (line) => {
                if (line.startsWith("===PLAYER:")) {
                    bar._currentPlayer = line.replace("===PLAYER:", "").replace("===", "").trim()
                    if (bar._currentPlayer) {
                        bar._pendingPlayers.push({ name: bar._currentPlayer, title: "", artist: "", status: "", artUrl: "" })
                    }
                } else {
                    const parts = line.trim().split("|")
                    if (parts.length >= 6 && bar._pendingPlayers.length > 0) {
                        const last = bar._pendingPlayers[bar._pendingPlayers.length - 1]
                        last.title = parts[0] || "No title"
                        last.artist = parts[1] || ""
                        last.status = parts[2] || ""
                        last.artUrl = parts[3] || ""
                        last.position = parseInt(parts[4]) || 0
                        last.length = parseInt(parts[5]) || 0
                    }
                }
            }
        }
        onExited: (code, status) => {
            const hash = JSON.stringify(bar._pendingPlayers)
            if (hash !== bar._mediaPlayersHash) {
                bar._mediaPlayersHash = hash
                bar.mediaPlayers = bar._pendingPlayers.slice()
                if (bar.mediaPlayers.length > 0) {
                    bar.mediaTitleText = bar.mediaPlayers[0].title
                    bar.mediaArtistText = bar.mediaPlayers[0].artist
                    bar.mediaStatusText = bar.mediaPlayers[0].status
                    bar.mediaArtUrl = bar.mediaPlayers[0].artUrl
                    bar.mediaTitle = bar.mediaTitleText
                } else {
                    bar.mediaTitleText = "No media playing"
                    bar.mediaArtistText = ""
                    bar.mediaStatusText = ""
                    bar.mediaArtUrl = ""
                    bar.mediaTitle = "No media"
                    bar.mediaPlayers = []
                }
            }
            bar._pendingPlayers = []
            bar._currentPlayer = ""
            // Dismiss the popup whenever nothing is playing.
            if (!bar.mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing") && mediaPopup.visible)
                mediaPopup.visible = false
        }
    }

    Process { id: mediaControlProc }

    function runMediaControl(player, action) {
        mediaControlProc.command = ["playerctl", "-p", player].concat(action)
        mediaControlProc.running = true
        // Re-poll shortly after so the status/position reflects the action immediately
        mediaRePollTimer.interval = 150
        mediaRePollTimer.running = false
        mediaRePollTimer.running = true
    }

    Timer {
        id: mediaTitleTimer
        interval: 2000
        running: true
        repeat: true
        onTriggered: { bar._pendingPlayers = []; mediaTitleProc.running = true }
        Component.onCompleted: { bar._pendingPlayers = []; mediaTitleProc.running = true }
    }

    Timer {
        id: mediaRePollTimer
        interval: 150
        repeat: false
        onTriggered: { bar._pendingPlayers = []; mediaTitleProc.running = true }
    }

    Process {
        id: cavaProc
        command: ["cava", "-p", "/home/thathsara/.config/quickshell/monochrome/cava/config"]
        running: true
        Component.onCompleted: running = true
        stdout: SplitParser {
            onRead: (line) => {
                const parts = line.trim().split(";")
                const vals = []
                for (let i = 0; i < parts.length; ++i) {
                    const n = parseInt(parts[i])
                    if (!isNaN(n)) vals.push(n)
                }
                if (vals.length) bar.visBars = vals
            }
        }
    }
    Timer {
        id: cavaStartTimer
        interval: 500
        running: true
        repeat: false
        onTriggered: cavaProc.running = true
    }

    Connections {
        target: Hyprland
        function onRawEvent(event) {
            if (event.name === "workspace" || event.name === "workspacev2")
                workspaceRefresh.restart()
        }
    }
    Timer {
        id: workspaceRefresh
        interval: 80
        onTriggered: {
            const ws = Hyprland.focusedWorkspace
            if (ws) bar.workspaceNumber = ws.name
        }
    }
    Component.onCompleted: {
        const ws = Hyprland.focusedWorkspace
        if (ws) bar.workspaceNumber = ws.name
    }

    property string clockText: Qt.formatDateTime(new Date(), "ddd, dd MMM HH:mm")

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: bar.clockText = Qt.formatDateTime(new Date(), "ddd, dd MMM HH:mm")
    }

    function closeOthers(except) {
        const windows = [audioManagerWindow, bluetoothManagerWindow, networkManagerWindow, notificationManagerWindow, controlCenterWindow, launcherWindow]
        for (let i = 0; i < windows.length; ++i) {
            const other = windows[i]
            if (!other || other === except || !other.visible)
                continue
            if (typeof other.close === "function")
                other.close()
            else
                other.visible = false
        }
    }

    function toggleManager(window) {
        if (!window)
            return
        if (window.visible && !window._isClosing) {
            window.close()
            return
        }
        if (window._isClosing) {
            window.open()
            return
        }
        closeOthers(window)
        window.open()
    }

    function capLabel(s) {
        if (!s)
            return s
        return s.charAt(0).toUpperCase() + s.slice(1).toLowerCase()
    }

    function volumeLabel() {
        const sink = Pipewire.defaultAudioSink
        if (!sink || !sink.audio)
            return capLabel("—")
        if (sink.audio.muted)
            return capLabel("MUTE")
        return capLabel("" + Math.round(sink.audio.volume * 100) + "%")
    }

    function volumeIcon() {
        const sink = Pipewire.defaultAudioSink
        if (!sink || !sink.audio)
            return "volume_off"
        if (sink.audio.muted || sink.audio.volume === 0)
            return "volume_off"
        if (sink.audio.volume < 0.5)
            return "volume_down"
        return "volume_up"
    }

    function mediaLabel() {
        for (let i = 0; i < bar.mediaPlayers.length; ++i) {
            const p = bar.mediaPlayers[i]
            if (p.status === "Playing")
                return capLabel(p.title || "MEDIA") + " - " + (p.artist || "")
        }
        if (bar.mediaPlayers.length > 0)
            return capLabel(bar.mediaPlayers[0].title || "MEDIA") + " - " + (bar.mediaPlayers[0].artist || "")
        return capLabel("MEDIA")
    }

    function networkInfo() {
        try {
            return _networkInfo();
        } catch (e) {
            return { connected: false, kind: "wifi", label: capLabel("NET OFF") };
        }
    }

    function _networkInfo() {
        // Classify a device by interface name / type. Wired = en*/eth*
        // or DeviceType.Wired, wifi = wl*/wlan* or DeviceType.Wifi.
        function kindOf(device) {
            if (!device)
                return ""
            const name = (device.name || "").toLowerCase()
            if (/^wl|wlan/.test(name) || name.indexOf("wifi") >= 0 || name.indexOf("wireless") >= 0)
                return "wifi"
            if (/^en|eth/.test(name) || name.indexOf("ethernet") >= 0)
                return "ethernet"
            try {
                const t = String(device.type).toLowerCase()
                if (t.indexOf("wifi") >= 0 || t.indexOf("wireless") >= 0)
                    return "wifi"
                if (t.indexOf("wired") >= 0 || t.indexOf("ethernet") >= 0)
                    return "ethernet"
            } catch (e) { /* ignore */ }
            return "ethernet" // unknown device => assume wired ethernet
        }

        // Single pass: track connected wired/wifi and any device kind.
        var connectedWired = ""
        var connectedWifi = ""
        var anyKind = ""
        for (let i = 0; i < Networking.devices.length; ++i) {
            const device = Networking.devices.get(i)
            if (!device)
                continue
            const kind = kindOf(device) || "ethernet"
            if (!anyKind)
                anyKind = kind
            if (device.connected) {
                if (kind === "ethernet")
                    connectedWired = "ethernet"
                else
                    connectedWifi = "wifi"
            }
        }
        // Rely on the global connectivity state as the source of truth.
        const connected = Networking.connectivity > 0 || connectedWired !== "" || connectedWifi !== ""
        if (connected) {
            const kind = connectedWired !== "" ? "ethernet" : (connectedWifi !== "" ? "wifi" : (anyKind || "ethernet"))
            return { connected: true, kind: kind, label: capLabel(kind === "ethernet" ? "ETHERNET" : "WI-FI") }
        }
        if (anyKind)
            return { connected: false, kind: anyKind, label: capLabel(anyKind === "ethernet" ? "DISCONNECTED" : "DISCONNECTED") }
        return { connected: false, kind: "wifi", label: capLabel(Networking.wifiEnabled ? "NET OFFLINE" : "NET OFF") }
    }

    function networkLabel() {
        return networkInfo().label
    }

    function networkIcon() {
        return networkInfo().kind === "ethernet" ? "lan" : "wifi"
    }

    function bluetoothIcon() {
        const adapter = Bluetooth.defaultAdapter
        if (!adapter)
            return bar.muted
        return adapter.enabled ? bar.textColor : bar.muted
    }

    function notificationIcon() {
        const count = notificationService ? notificationService.history.length : 0
        return count > 0 ? "notifications_unread" : "notifications"
    }

    Rectangle {
        anchors.fill: parent
        color: bar.bg
    }

    // Left: compact launcher / workspace area
    RowLayout {
        id: leftSide
        anchors.left: parent.left
        anchors.leftMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Text {
            text: "家"
            color: bar.textColor
            font.family: bar.japaneseFont
            font.weight: 700
            font.pixelSize: bar.globalSize
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    fileManagerOpen.command = ["kitty", "yazi"]
                    fileManagerOpen.running = true
                }
            }
        }

        Rectangle { width: 1; height: 17; color: bar.accent; opacity: 0.75 }

        Text {
            text: "ことば"
            color: bar.textColor
            font.family: bar.japaneseFont
            font.weight: 700
            font.pixelSize: bar.globalSize
            verticalAlignment: Text.AlignVCenter

            MouseArea {
                anchors.fill: parent
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                    bar.kotofetchOutput = ""
                    kotofetchText.opacity = 0.0
                    kotofetchPopup.visible = true
                    kotofetchFadeIn.start()
                    kotofetchProc.running = true
                  }
            }
        }

        Rectangle { width: 1; height: 17; color: bar.accent; opacity: 0.75 }

        Text {
            text: "WS " + bar.workspaceNumber
            color: bar.textColor
            font.family: bar.globalFont
            font.weight: 700
            font.pixelSize: bar.globalSize
            verticalAlignment: Text.AlignVCenter
        }

        Rectangle { width: 1; height: 17; color: bar.accent; opacity: 0.75 }

    }
    // Audio visualizer (cava)
    Item {
        anchors.left: parent.left
        anchors.leftMargin: 150
        anchors.top: parent.top
        anchors.topMargin: 12
        width: 12 * 3 + 11 * 2
        height: 10
        opacity: bar.mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing") ? 1.0 : 0.0
        Behavior on opacity { NumberAnimation { duration: 300; easing.type: Easing.InOutQuad } }
        Row {
            anchors.top: parent.top
            spacing: 2
            Repeater {
                model: 12
                Rectangle {
                    width: 3
                    height: (bar.visBars[index] || 0) * 2 + 2
                    color: bar.textColor
                    radius: 1
                }
            }
        }
    }
    // Center: date and time
    Text {
        anchors.centerIn: parent
        text: bar.clockText
        color: bar.textColor
        font.family: bar.globalFont
        font.pixelSize: 15
        font.weight: Font.Medium
        verticalAlignment: Text.AlignVCenter

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                calenderOpen.command = ["kitty", "calcure"]
                calenderOpen.running = true
            }
        }
    }

    // Right: live manager status. Icon + text label.
    RowLayout {
        id: rightSide
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        spacing: 6

        Text {
            id: mediaBtnIcon
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.textColor
            text: "play_circle"
            verticalAlignment: Text.AlignVCenter
            opacity: bar.mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing") ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 800; easing.type: Easing.InOutQuad } }
            TapHandler { enabled: bar.mediaPlaying; onTapped: mediaPopup.visible = !mediaPopup.visible }
        }

        Text {
            Layout.fillWidth: true
            Layout.maximumWidth: 250
            text: bar.mediaLabel()
            color: bar.textColor
            font.family: bar.globalFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
            elide: Text.ElideRight
            opacity: bar.mediaPlayers.some(p => (p.status || "").toLowerCase() === "playing") ? 1.0 : 0.0
            Behavior on opacity { NumberAnimation { duration: 800; easing.type: Easing.InOutQuad } }
            TapHandler { enabled: bar.mediaPlaying; onTapped: mediaPopup.visible = !mediaPopup.visible }
        }

        Rectangle { width: 1; height: 17; color: bar.muted; opacity: 0.7 }

        Text {
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.textColor
            text: bar.volumeIcon()
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.audioManagerWindow) }
        }

        Text {
            text: bar.volumeLabel()
            color: bar.textColor
            font.family: bar.globalFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.audioManagerWindow) }
        }

        Rectangle { width: 1; height: 17; color: bar.muted; opacity: 0.7 }

        Text {
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.textColor
            text: bar.networkIcon()
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.networkManagerWindow) }
        }

        Text {
            text: bar.networkLabel()
            color: bar.textColor
            font.family: bar.globalFont
            font.pixelSize: 15
            font.weight: Font.Medium
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.networkManagerWindow) }
        }

        Rectangle { width: 1; height: 17; color: bar.muted; opacity: 0.7 }

        Text {
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.bluetoothIcon()
            text: "bluetooth"
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.bluetoothManagerWindow) }
        }
 
        Rectangle { width: 1; height: 17; color: bar.muted; opacity: 0.7 }

        Text {
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.textColor
            text: bar.notificationIcon()
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.notificationManagerWindow) }
        }

        Rectangle { width: 1; height: 17; color: bar.muted; opacity: 0.7 }

        Text {
            font.family: "Material Symbols Rounded"
            font.pixelSize: 14
            font.weight: Font.Medium
            color: bar.textColor
            text: "apps"
            verticalAlignment: Text.AlignVCenter
            TapHandler { onTapped: bar.toggleManager(bar.controlCenterWindow) }
        }

    }
    PopupWindow {
        id: kotofetchPopup
        implicitWidth: 1000
        implicitHeight: 360
        color: Colors.bg
        visible: false

        anchor {
            window: bar
            rect.x: (bar.width - 1000) / 2
            rect.y: 400
            rect.width: 1000
            rect.height: 1
            edges: Edges.Top
            gravity: Edges.Top
        }

            Rectangle {
                id: kotofetchBg
                anchors.fill: parent
                color: Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt

            Text {
                id: kotofetchText
                anchors.fill: parent
                anchors.margins: 12
                text: bar.kotofetchOutput
                color: bar.textColor
                font.family: bar.globalFont
                font.pixelSize: 20
                wrapMode: Text.Wrap
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
            }
        }

        NumberAnimation {
            id: kotofetchFadeIn
            target: kotofetchText
            property: "opacity"
            from: 0.0
            to: 1.0
            duration: 2000
            easing.type: Easing.OutCubic
        }

        Timer {
            id: kotofetchHold
            interval: 6000
            onTriggered: kotofetchFade.start()
        }

        NumberAnimation {
            id: kotofetchFade
            target: kotofetchText
            property: "opacity"
            from: 1.0
            to: 0.0
            duration: 600
            onFinished: kotofetchPopup.visible = false
        }
    }
    PopupWindow {
        id: mediaPopup
        implicitWidth: 500
        implicitHeight: 300
        color: Colors.bg
        visible: false

        Keys.onEscapePressed: mediaPopup.visible = false

        anchor {
            window: bar
            rect.x: bar.width - 400 - 14
            rect.y: bar.height + 8
            rect.width: 400
            rect.height: 1
            edges: Edges.Top
            gravity: Edges.Bottom
        }

        Rectangle {
            anchors.fill: parent
            color: Colors.bg
            border.width: 1
            border.color: Colors.surfaceAlt

            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 20
                spacing: 15

                RowLayout {
                    Layout.fillWidth: true
                    ColumnLayout {
                        spacing: 2
                        Text { text: "MEDIA PLAYERS"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                        Text { text: bar.mediaPlayers.length + " active"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 13 }
                    }
                    Item { Layout.fillWidth: true }
                }

                ListView {
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    clip: true
                    spacing: 6
                    model: bar.mediaPlayers
                    delegate: Rectangle {
                        width: ListView.view.width
                        height: 100
                        color: Colors.surfaceAlt
                        radius: 6

                        ColumnLayout {
                            anchors.fill: parent
                            anchors.margins: 8
                            spacing: 6

                            RowLayout {
                                spacing: 12

                                Image {
                                    Layout.preferredWidth: 50
                                    Layout.preferredHeight: 50
                                    source: modelData.artUrl || ""
                                    visible: (modelData.artUrl || "") !== ""
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: true
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 4

                                    Text {
                                         text: modelData.title || "No title"
                                         color: Colors.text
                                         font.family: "Iosevka NFP"
                                         font.pixelSize: 12
                                         font.weight: Font.DemiBold
                                         elide: Text.ElideRight
                                         Layout.fillWidth: true
                                    }

                                    Text {
                                         text: modelData.artist || ""
                                         color: Colors.accent
                                         font.family: "Iosevka NFP"
                                         font.pixelSize: 10
                                         elide: Text.ElideRight
                                         Layout.fillWidth: true
                                    }

                                    Text {
                                        text: (modelData.status || "") + "  ·  " + (modelData.name || "")
                                        color: Colors.muted
                                        font.family: "Iosevka NFP"
                                        font.pixelSize: 12
                                        elide: Text.ElideRight
                                    }
                                }

                                Item { Layout.fillWidth: true }

                                RowLayout {
                                    spacing: 8
                                    Layout.alignment: Qt.AlignRight

                                    Rectangle {
                                        width: 32; height: 32
                                        radius: 2
                                        color: prevBtn.containsMouse ? "#4a4a4a" : "#2a2a2a"
                                        border.color: "#3a3a3a"
                                        border.width: 1
                                        scale: prevBtn.pressed ? 0.92 : 1.0

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰒮"
                                            font.family: "Material Symbols Rounded"
                                            font.pixelSize: 14
                                            color: Colors.text
                                        }

                                        MouseArea {
                                            id: prevBtn
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: bar.runMediaControl(modelData.name, ["previous"])
                                        }
                                    }

                                        Rectangle {
                                            width: 32; height: 32
                                            radius: 2
                                            color: playBtn.containsMouse ? "#4a4a4a" : "#2a2a2a"
                                            border.color: "#3a3a3a"
                                            border.width: 1
                                            scale: playBtn.pressed ? 0.92 : 1.0

                                        Text {
                                            anchors.centerIn: parent
                                            text: modelData.status === "Playing" ? "󰏤" : "󰐊"
                                            font.family: "Material Symbols Rounded"
                                            font.pixelSize: 14
                                            color: Colors.text
                                        }

                                        MouseArea {
                                            id: playBtn
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: bar.runMediaControl(modelData.name, ["play-pause"])
                                        }
                                    }

                                    Rectangle {
                                        width: 32; height: 32
                                        radius: 2
                                        color: nextBtn.containsMouse ? "#4a4a4a" : "#2a2a2a"
                                        border.color: "#3a3a3a"
                                        border.width: 1
                                        scale: nextBtn.pressed ? 0.92 : 1.0

                                        Text {
                                            anchors.centerIn: parent
                                            text: "󰒭"
                                            font.family: "Material Symbols Rounded"
                                            font.pixelSize: 14
                                            color: Colors.text
                                        }

                                        MouseArea {
                                            id: nextBtn
                                            anchors.fill: parent
                                            cursorShape: Qt.PointingHandCursor
                                            onClicked: bar.runMediaControl(modelData.name, ["next"])
                                        }
                                    }
                                }
                            }

                            Rectangle {
                                Layout.fillWidth: true
                                height: 5
                                color: "#5a5a5a"
                                radius: 2

                                Rectangle {
                                    width: modelData.length > 0 ? (modelData.position / modelData.length) * parent.width : 0
                                    height: parent.height
                                    color: Colors.accent
                                    radius: 2

                                    MouseArea {
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: (mouse) => {
                                            const ratio = Math.max(0, Math.min(1, mouse.x / parent.width))
                                            const pos = Math.round(ratio * modelData.length / 1000000)
                                            bar.runMediaControl(modelData.name, ["position", pos.toString()])
                                        }
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
