import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import qs.Colors 1.0

FloatingWindow {
    id: root
    required property var service
    visible: false
    title: "Notification Manager"
    width: 560
    height: 500
    color: "transparent"

    onClosed: {
       root.visible = false
    }

    Rectangle { anchors.fill: parent; color: Colors.bg; radius: 0; border.width: 1; border.color: Colors.surfaceAlt }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "NOTIFICATIONS"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text { text: root.service.history.length + " stored notifications"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 13 }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "CLEAR ALL"
                color: Colors.accent
                font.family: "Iosevka NFP"
                font.pixelSize: 12
                TapHandler {
                    onTapped: root.service.clearHistory()
                }
            }
            Text {
                text: "ESC"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 12
                TapHandler { onTapped: root.visible = false }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 6
            model: root.service.history

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: 88
                radius: 0
                color: Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 10
                    spacing: 4
                    RowLayout {
                        Layout.fillWidth: true
                        Text { Layout.fillWidth: true; text: modelData.appName || "Notification"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 12 }
                        Text {
                            text: "DISMISS"
                            color: Colors.accent
                            font.family: "Iosevka NFP"
                            font.pixelSize: 11
                             TapHandler {
                                onTapped: {
                                    root.service.removeFromHistory(modelData)
                                }
                            }
                        }
                    }
                    Text { Layout.fillWidth: true; text: modelData.summary; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 14; font.weight: Font.DemiBold; elide: Text.ElideRight }
                    Text { Layout.fillWidth: true; text: modelData.body; color: Colors.accent; font.family: "Iosevka NFP"; font.pixelSize: 12; maximumLineCount: 2; elide: Text.ElideRight; textFormat: Text.PlainText }
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.service.history.length === 0
                text: "No notifications"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 14
            }
        }
    }
    Keys.onEscapePressed: root.visible = false
}
