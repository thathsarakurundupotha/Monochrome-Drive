import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Wayland

PanelWindow {
    id: root
    required property var service

    anchors {
        top: true
        right: true
    }
    margins {
        top: 18
        right: 18
    }
    implicitWidth: 350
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
        width: 350
        spacing: 9

        Repeater {
            model: root.service.trackedNotifications

            delegate: Rectangle {
                required property var modelData
                width: 350
                height: Math.min(cardColumn.implicitHeight + 22, 180)
                radius: 0
                color: "#18181b"
                border.width: 1
                border.color: "#3f3f42"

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
                            color: "#7a7c7d"
                            font.family: "Iosevka NFP"
                            font.pixelSize: 10
                            elide: Text.ElideRight
                        }
                        Text {
                            text: "DISMISS"
                            color: "#b2b2b2"
                            font.family: "Iosevka NFP"
                            font.pixelSize: 9
                            TapHandler { onTapped: modelData.dismiss() }
                        }
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.summary
                        color: "#e5e7eb"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        wrapMode: Text.Wrap
                    }

                    Text {
                        Layout.fillWidth: true
                        text: modelData.body
                        color: "#b2b2b2"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        wrapMode: Text.Wrap
                        maximumLineCount: 4
                        elide: Text.ElideRight
                        textFormat: Text.PlainText
                    }
                }

                Timer {
                    interval: modelData.expireTimeout > 0 ? modelData.expireTimeout * 1000 : 6000
                    running: true
                    repeat: false
                    onTriggered: modelData.expire()
                }

                Component.onCompleted: x = 0
            }
        }
    }
}
