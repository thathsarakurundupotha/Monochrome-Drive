import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Services.Pipewire

FloatingWindow {
    id: root
    visible: false
    title: "Audio Manager"
    width: 560
    height: 500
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
        color: "#18181b"
        radius: 0
        border.width: 1
        border.color: "#3f3f42"
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 15

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "AUDIO"; color: "#e5e7eb"; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text { text: Pipewire.ready ? "PipeWire connected" : "Connecting to PipeWire..."; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 13 }
            }
            Item { Layout.fillWidth: true }
            Text { text: "ESC"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12 }
        }

        TextField {
            id: filterField
            Layout.fillWidth: true
            placeholderText: "Filter devices..."
            placeholderTextColor: "#7a7c7d"
            color: "#e5e7eb"
            selectionColor: "#b2b2b2"
            selectedTextColor: "#18181b"
            background: Rectangle { color: "#18181b"; radius: 0; border.width: 1; border.color: filterField.activeFocus ? "#b2b2b2" : "#3f3f42" }
            font.family: "Iosevka NFP"
            font.pixelSize: 15
            Keys.onEscapePressed: root.visible = false
        }

        Text { text: "OUTPUT"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }

        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: Pipewire.defaultAudioSink ? Pipewire.defaultAudioSink.description : "No output device"
                color: "#e5e7eb"
                font.family: "Iosevka NFP"
                font.pixelSize: 15
                elide: Text.ElideRight
            }
            Text {
                text: Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio ? Math.round(Pipewire.defaultAudioSink.audio.volume * 100) + "%" : "—"
                color: "#b2b2b2"
                font.family: "Iosevka NFP"
                font.pixelSize: 14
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
                color: "#3f3f42"
                radius: 2
                Rectangle {
                    width: parent.visualPosition * parent.width
                    height: parent.height
                    color: "#b2b2b2"
                    radius: 2
                }
            }
            handle: Rectangle {
                x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                y: parent.topPadding + (parent.availableHeight - height) / 2
                implicitWidth: 14
                implicitHeight: 14
                radius: 7
                color: "#ffffff"
                border.color: "#b2b2b2"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "Mute output"; color: "#e5e7eb"; font.family: "Iosevka NFP"; font.pixelSize: 14 }
            Rectangle {
                width: 70; height: 24
                radius: 4
                color: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) ? "#3f3f42" : "#18181b"
                border.width: 1
                border.color: "#3f3f42"
                Text {
                    anchors.centerIn: parent
                    text: (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio && Pipewire.defaultAudioSink.audio.muted) ? "ON" : "OFF"
                    color: "#e5e7eb"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (Pipewire.defaultAudioSink && Pipewire.defaultAudioSink.audio) Pipewire.defaultAudioSink.audio.muted = !Pipewire.defaultAudioSink.audio.muted
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#3f3f42" }

        Text { text: "INPUT"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }
        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: Pipewire.defaultAudioSource ? Pipewire.defaultAudioSource.description : "No input device"
                color: "#e5e7eb"
                font.family: "Iosevka NFP"
                font.pixelSize: 15
                elide: Text.ElideRight
            }
            Text {
                text: Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio ? Math.round(Pipewire.defaultAudioSource.audio.volume * 100) + "%" : "—"
                color: "#b2b2b2"
                font.family: "Iosevka NFP"
                font.pixelSize: 14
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
                color: "#3f3f42"
                radius: 2
                Rectangle {
                    width: parent.visualPosition * parent.width
                    height: parent.height
                    color: "#b2b2b2"
                    radius: 2
                }
            }
            handle: Rectangle {
                x: parent.leftPadding + parent.visualPosition * (parent.availableWidth - width)
                y: parent.topPadding + (parent.availableHeight - height) / 2
                implicitWidth: 14
                implicitHeight: 14
                radius: 7
                color: "#ffffff"
                border.color: "#b2b2b2"
            }
        }
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Mute input"; color: "#e5e7eb"; font.family: "Iosevka NFP"; font.pixelSize: 14 }
            Rectangle {
                width: 70; height: 24
                radius: 4
                color: (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio && Pipewire.defaultAudioSource.audio.muted) ? "#3f3f42" : "#18181b"
                border.width: 1
                border.color: "#3f3f42"
                Text {
                    anchors.centerIn: parent
                    text: (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio && Pipewire.defaultAudioSource.audio.muted) ? "ON" : "OFF"
                    color: "#e5e7eb"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (Pipewire.defaultAudioSource && Pipewire.defaultAudioSource.audio) Pipewire.defaultAudioSource.audio.muted = !Pipewire.defaultAudioSource.audio.muted
                }
            }
        }

        Rectangle { Layout.fillWidth: true; height: 1; color: "#3f3f42" }

        Text { text: "AVAILABLE OUTPUTS"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }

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
            onActivated: if (currentIndex >= 0) Pipewire.preferredDefaultAudioSink = sinkNodes[currentIndex]
            delegate: ItemDelegate {
                width: parent.width
                text: modelData.description
                font.family: "Iosevka NFP"
                font.pixelSize: 14
                highlighted: ComboBox.highlightedIndex === index
                contentItem: Text {
                    text: modelData.description
                    color: highlighted ? "#18181b" : "#e5e7eb"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 14
                    elide: Text.ElideRight
                    verticalAlignment: Text.AlignVCenter
                }
                background: Rectangle {
                    color: highlighted ? "#b2b2b2" : (modelData === Pipewire.defaultAudioSink ? "#3f3f42" : "transparent")
                    radius: 4
                }
            }
            popup: Popup {
                y: parent.height + 4
                width: parent.width
                implicitHeight: Math.min(contentItem.implicitHeight, 240)
                padding: 4
                background: Rectangle {
                    color: "#18181b"
                    border.width: 1
                    border.color: "#3f3f42"
                    radius: 6
                }
                contentItem: ListView {
                    clip: true
                    implicitHeight: contentHeight
                    model: parent.parent.model
                    currentIndex: parent.parent.currentIndex
                    spacing: 2
                    delegate: parent.parent.delegate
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
                color: "#e5e7eb"
                font.family: "Iosevka NFP"
                font.pixelSize: 14
                elide: Text.ElideRight
                verticalAlignment: Text.AlignVCenter
            }
            background: Rectangle {
                color: "#18181b"
                border.width: 1
                border.color: "#3f3f42"
                radius: 4
            }
        }
    }
    Keys.onEscapePressed: root.visible = false
}
