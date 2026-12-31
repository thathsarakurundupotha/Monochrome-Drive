import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland
import qs.Colors 1.0

PanelWindow {
    id: root
    required property var service

    anchors {
        top: true
        right: true
    }
    margins {
        top: 18
        right: 0
    }
    implicitWidth: 400
    implicitHeight: 760
    color: "transparent"
    exclusiveZone: 0
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    mask: Region {
      item: notifcationPanel
    }

    Column {
        id: notifcationPanel
        anchors.top: parent.top
        anchors.right: parent.right
        width: 400
        spacing: 9

        Repeater {
            model: root.service.trackedNotifications

            delegate: Rectangle {
                id: card
                required property var modelData
                width: 380
                height: Math.min(cardColumn.implicitHeight + 22, 180)
                radius: 0
                color: Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                x: (width + 18)

                Behavior on x {
                    NumberAnimation { duration: 300; easing.type: Easing.OutCubic }
                }

                ColumnLayout {
                    id: cardColumn
                    anchors.fill: parent
                    anchors.margins: 12
                    spacing: 6

                    RowLayout {
                        Layout.fillWidth: true
                        Text {
                            Layout.fillWidth: true
                            text: modelData.appName || "Notification"
                            color: Colors.muted
                            font.family: "Iosevka NFP"
                             font.pixelSize: 12
                            elide: Text.ElideRight
                        }
                        Text {
                            text: "DISMISS"
                            color: Colors.accent
                            font.family: "Iosevka NFP"
                             font.pixelSize: 13
                            TapHandler { onTapped: { card.x = card.width + 18; dismissDelay.start() } }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.summary
                        color: Colors.text
                        font.family: "Iosevka NFP"
                         font.pixelSize: 15
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.body
                        color: Colors.accent
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }

                Timer {
                    id: expireTimer
                    interval: modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : 6000
                    running: true
                    repeat: false
                    onTriggered: { card.x = card.width + 18; expireDelay.start() }
                }

                Timer {
                    id: expireDelay
                    interval: 220
                    repeat: false
                    onTriggered: modelData.expire()
                }

                Timer {
                    id: dismissDelay
                    interval: 220
                    repeat: false
                    onTriggered: modelData.dismiss()
                }

                Component.onCompleted: x = 0
            }
        }
    }
}
