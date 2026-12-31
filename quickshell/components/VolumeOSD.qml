import QtQuick
import Quickshell
import QtQuick.Layouts
import Quickshell.Wayland
import qs.Colors 1.0
import Quickshell.Services.Pipewire

PanelWindow {
    id: root
    anchors { top: true; right: true }
    margins { top: 16; right: 16 }
    implicitWidth: 220
    implicitHeight: 64
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusiveZone: 0

    property bool show: false


    property real lastVolume: -1
    property bool lastMuted: false

    Timer {
        id: pollTimer
        interval: 100
        running: true
        repeat: true
        onTriggered: {
            var sink = Pipewire.defaultAudioSink
            var audio = sink && sink.audio ? sink.audio : null
            var vol = audio ? audio.volume : 0
            var muted = audio ? audio.muted : false
            if (lastVolume < 0) { lastVolume = vol; lastMuted = muted; return }
            if (vol !== lastVolume || muted !== lastMuted) {
                lastVolume = vol
                lastMuted = muted
                root.show = true
                hideTimer.restart()
            }
        }
    }

    Timer {
        id: hideTimer
        interval: 1500
        onTriggered: root.show = false
    }

    visible: root.show

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
        radius: 0
        border.width: 1
        border.color: Colors.surfaceAlt
        opacity: 0.95

        RowLayout {
            anchors.fill: parent
            anchors.margins: 12
            spacing: 12

            Text {
                text: {
                    if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) return "volume_off"
                    var v = Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0
                    if (v >= 0.66) return "volume_up"
                    if (v >= 0.33) return "volume_down"
                    if (v === 0) return "volume_off"
                    return "volume_mute"
                }
                color: Colors.text
                font.family: "Material Symbols Rounded"
                font.pixelSize: 22
                font.features: ({ "liga": 1, "clig": 1 })
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 4

                Text {
                    text: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) ? "Muted" : Math.round((Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0) * 100) + "%"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 16
                    font.weight: Font.DemiBold
                }

                Rectangle {
                    Layout.fillWidth: true
                    height: 4
                    radius: 2
                    color: Colors.surfaceAlt

                    Rectangle {
                        width: parent.width * Math.min(1, Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0)
                        height: parent.height
                        radius: 2
                        color: Colors.accent
                    }
                }
            }
        }
    }
}
