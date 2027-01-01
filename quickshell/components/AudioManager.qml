import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire
import qs.Colors 1.0

AnimatedFloatingWindow {
    id: root
    visible: false
    title: "Audio Manager"
    width: 560
    height: 600
    color: "transparent"

    onClosed: {
       root.visible = false
    }

    property string filter: ""

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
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
                Text { text: "AUDIO"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 17; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text { text: Pipewire.ready ? "PipeWire connected" : "Connecting to PipeWire..."; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 15 }
            }
            Item { Layout.fillWidth: true }
        }

        TextField {
            id: filterField
            Layout.fillWidth: true
            placeholderText: "Filter devices..."
            placeholderTextColor: Colors.muted
            color: Colors.text
            selectionColor: Colors.accent
            selectedTextColor: Colors.bg
            background: Rectangle { color: Colors.bg; radius: 0; border.width: 1; border.color: filterField.activeFocus ? Colors.accent : Colors.surfaceAlt }
            font.family: "Iosevka NFP"
            font.pixelSize: 17
            Keys.onEscapePressed: root.close()
        }

        Text { text: "OUTPUT"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 14; font.letterSpacing: 1.2 }

        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.description : "No output device"
                color: Colors.text
                font.family: "Iosevka NFP"
                font.pixelSize: 17
                elide: Text.ElideRight
            }
            Text {
                text: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + "%" : "—"
                color: Colors.accent
                font.family: "Iosevka NFP"
                font.pixelSize: 16
            }
        }

        Slider {
            id: outputSlider
            Layout.fillWidth: true
            from: 0
            to: 1.5
            value: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Pipewire.defaultAudioSink.audio.volume : 0
            enabled: !!(Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio)
            onMoved: if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) Pipewire.defaultAudioSink.audio.volume = value

            background: Rectangle {
                implicitWidth: 200
                implicitHeight: 4
                color: Colors.surfaceAlt
                radius: 2
                Rectangle {
                    width: parent.visualPosition * parent.width
                    height: parent.height
                    color: Colors.accent
                    radius: 2
                }
            }
            handle: Rectangle {
                x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                y: parent.topPadding + (parent.availableHeight - height) / 2
                implicitWidth: 14
                implicitHeight: 14
                radius: 7
                color: Colors.white
                border.color: Colors.accent
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Mute output"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 16 }
            Rectangle {
                width: 70; height: 24
                radius: 4
                color: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) ? Colors.surfaceAlt : Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                Text {
                    anchors.centerIn: parent
                    text: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) ? "ON" : "OFF"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Colors.surfaceAlt }

        Text { text: "INPUT"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 14; font.letterSpacing: 1.2 }
        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.description : "No input device"
                color: Colors.text
                font.family: "Iosevka NFP"
                font.pixelSize: 17
                elide: Text.ElideRight
            }
            Text {
                text: Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio ? Math.round(Pipewire.defaultAudioSource.audio.volume * 100) + "%" : "—"
                color: Colors.accent
                font.family: "Iosevka NFP"
                font.pixelSize: 16
            }
        }
        Slider {
            Layout.fillWidth: true
            from: 0
            to: 1.5
            value: Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio ? Pipewire.defaultAudioSource.audio.volume : 0
            enabled: !!(Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio)
            onMoved: if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) Pipewire.defaultAudioSource.audio.volume = value

            background: Rectangle {
                implicitWidth: 200
                implicitHeight: 4
                color: Colors.surfaceAlt
                radius: 2
                Rectangle {
                    width: parent.visualPosition * parent.width
                    height: parent.height
                    color: Colors.accent
                    radius: 2
                }
            }
            handle: Rectangle {
                x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                y: parent.topPadding + (parent.availableHeight - height) / 2
                implicitWidth: 14
                implicitHeight: 14
                radius: 7
                color: Colors.white
                border.color: Colors.accent
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Mute input"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 16 }
            Rectangle {
                width: 70; height: 24
                radius: 4
                color: (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio && Pipewire.defaultAudioSource.audio.muted) ? Colors.surfaceAlt : Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                Text {
                    anchors.centerIn: parent
                    text: (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio && Pipewire.defaultAudioSource.audio.muted) ? "ON" : "OFF"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) Pipewire.defaultAudioSource.audio.muted = !Pipewire.defaultAudioSource.audio.muted
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: Colors.surfaceAlt }

        Text { text: "AVAILABLE OUTPUTS"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 14; font.letterSpacing: 1.2 }

        property var sinkNodes: {
            var out = [];
            if (Pipewire.nodes) {
                for (var i = 0; i < Pipewire.nodes.length; i++) {
                    var n = Pipewire.nodes[i];
                    if (n.isSink && (!filterField.text || n.description.toLowerCase().includes(filterField.text.toLowerCase()))) out.push(n);
                }
            }
            return out;
        }

        ComboBox {
            Layout.fillWidth: true
            model: sinkNodes
            textRole: "description"
            currentIndex: {
                for (var i = 0; i < sinkNodes.length; i++) {
                    if (sinkNodes[i] === Pipewire.defaultAudioSink) return i;
                }
                return -1;
            }
            onActivated: (index) => {
                if (index >= 0)
                    Pipewire.preferredDefaultAudioSink = sinkNodes[index]
            }
            delegate: ItemDelegate {
                width: parent.width
                text: modelData.description
                font.family: "Iosevka NFP"
                font.pixelSize: 16
                highlighted: ComboBox.highlightedIndex === index
                contentItem: Text {
                    text: modelData.description
                    color: highlighted ? Colors.bg : Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 16
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: highlighted ? Colors.accent : (modelData === Pipewire.defaultAudioSink ? Colors.surfaceAlt : "transparent")
                    radius: 4
                }
            }
            popup: Popup {
                y: parent.height + 4
                width: parent.width
                implicitHeight: Math.min(contentItem.implicitHeight, 240)
                padding: 4
                background: Rectangle {
                    color: Colors.bg
                    border.width: 1
                    border.color: Colors.surfaceAlt
                    radius: 6
                }
                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: parent.parent.model
                    currentIndex: parent.parent.currentIndex
                    spacing: 2
                    delegate: ItemDelegate {
                        width: parent.width
                        text: modelData.description
                        font.family: "Iosevka NFP"
                        font.pixelSize: 16
                        highlighted: currentIndex === index
                        contentItem: Text {
                            text: modelData.description
                            color: highlighted ? Colors.bg : Colors.text
                            font.family: "Iosevka NFP"
                            font.pixelSize: 16
                            elide: Text.ElideRight
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            color: highlighted ? Colors.accent : (modelData === Pipewire.defaultAudioSink ? Colors.surfaceAlt : "transparent")
                            radius: 4
                        }
                    }
                }
            }
            indicator: Canvas {
                x: parent.width - width - 12
                y: (parent.height - height) / 2
                width: 10
                height: 6
                contextType: "2d"
                onPaint: {
                    context.reset();
                    context.moveTo(0, 0);
                    context.lineTo(width, 0);
                    context.lineTo(width / 2, height);
                    context.closePath();
                    context.fillStyle = "#b2b2b2";
                    context.fill();
                }
            }
            contentItem: Text {
                leftPadding: 12
                rightPadding: 30
                topPadding: 6
                bottomPadding: 6
                text: (Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.description : "No output device")
                color: Colors.text
                font.family: "Iosevka NFP"
                font.pixelSize: 16
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                radius: 4
            }
        }
    }
    Keys.onEscapePressed: root.close()
}
