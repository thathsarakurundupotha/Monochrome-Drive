import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Colors 1.0

FloatingWindow {
    id: root
    visible: false
    title: "Media Player"
    width: 560
    height: 220
    color: "transparent"

    onClosed: {
        root.visible = false
    }

    property string player: ""

    Process {
        id: mediaProc
        command: ["playerctl", "metadata", "--format", "{{title}}|{{artist}}|{{status}}|{{mpris:artUrl}}"]
        running: false
        stdout: SplitParser {
            onRead: (line) => {
                const parts = line.trim().split("|")
                if (parts.length >= 4) {
                    root.titleText = parts[0]
                    root.artistText = parts[1]
                    root.statusText = parts[2]
                    root.artUrl = parts[3] || ""
                }
            }
        }
        onExited: (code, status) => {
            if (code === 0) return
            root.titleText = "No media playing"
            root.artistText = ""
            root.statusText = ""
        }
    }

    property string titleText: "No media playing"
    property string artistText: ""
    property string statusText: ""
    property string artUrl: ""

    Timer {
        id: pollTimer
        interval: 2000
        running: root.visible
        repeat: true
        onTriggered: mediaProc.running = true
    }

    Component.onCompleted: {
        mediaProc.running = true
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
        radius: 0
        border.width: 1
        border.color: Colors.surfaceAlt
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "MEDIA"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text { text: root.statusText === "Playing" ? "Now playing" : "Paused"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 13 }
            }
            Item { Layout.fillWidth: true }
            Text { text: "ESC"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 12 }
        }

        Image {
            Layout.preferredWidth: 80
            Layout.preferredHeight: 80
            source: root.artUrl
            visible: root.artUrl !== ""
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            cache: true
        }

        Text {
            text: root.titleText
            color: Colors.text
            font.family: "Iosevka NFP"
            font.pixelSize: 24
            font.weight: Font.DemiBold
            elide: Text.ElideRight
            wrapMode: Text.NoWrap
        }

        Text {
            text: root.artistText
            color: Colors.accent
            font.family: "Iosevka NFP"
            font.pixelSize: 16
            elide: Text.ElideRight
            wrapMode: Text.NoWrap
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Colors.surfaceAlt }

        RowLayout {
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: root.statusText === "Playing" ? "󰐊" : "󰐊"
                font.family: "Material Symbols Rounded"
                font.pixelSize: 18
                color: Colors.accent
            }

            Text {
                text: root.statusText === "Playing" ? "Playing" : "Paused"
                color: Colors.text
                font.family: "Iosevka NFP"
                font.pixelSize: 15
            }

            Item { Layout.fillWidth: true }
        }
    }

    Keys.onEscapePressed: root.visible = false
}
