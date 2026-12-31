import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import qs.Colors 1.0

FloatingWindow {
    id: root
    visible: false
    title: "Bluetooth Manager"
    width: 560
    height: 500
    color: "transparent"

    onClosed: {
       root.visible = false
    }


    property string filter: ""
    readonly property var adapter: Bluetooth.defaultAdapter

    Rectangle { anchors.fill: parent; color: Colors.bg; radius: 0; border.width: 1; border.color: Colors.surfaceAlt }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 13

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "BLUETOOTH"; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text { text: root.adapter ? root.adapter.name + " · " + (root.adapter.enabled ? "On" : "Off") : "No adapter detected"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 13 }
              }
            Item {Layout.fillWidth: true}  
            Rectangle {
                width: 70; height: 24
                radius: 4
                enabled: !!root.adapter
                color: (root.adapter && root.adapter.enabled) ? Colors.surfaceAlt : Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                Text {
                    anchors.centerIn: parent
                    text: (root.adapter && root.adapter.enabled) ? "ON" : "OFF"
                    color: (root.adapter ? Colors.text : Colors.muted)
                    font.family: "Iosevka NFP"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (root.adapter) root.adapter.enabled = !root.adapter.enabled
                }
            }
        }

        TextField {
            id: search
            Layout.fillWidth: true
            placeholderText: "Filter devices..."
            placeholderTextColor: Colors.muted
            color: Colors.text
            background: Rectangle { color: Colors.bg; radius: 0; border.width: 1; border.color: search.activeFocus ? Colors.accent : Colors.surfaceAlt }
            font.family: "Iosevka NFP"
            font.pixelSize: 15
            Keys.onEscapePressed: root.visible = false
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "DEVICES"; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }
            Item { Layout.fillWidth: true }
            Text {
                text: root.adapter && root.adapter.discovering ? "SCANNING" : "SCAN"
                color: Colors.accent
                font.family: "Iosevka NFP"
                font.pixelSize: 12
            }
            Rectangle {
                width: 70; height: 24
                radius: 4
                enabled: !!(root.adapter && root.adapter.enabled)
                color: (root.adapter && root.adapter.discovering) ? Colors.surfaceAlt : Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt
                Text {
                    anchors.centerIn: parent
                    text: (root.adapter && root.adapter.discovering) ? "ON" : "OFF"
                    color: (root.adapter && root.adapter.enabled ? Colors.text : Colors.muted)
                    font.family: "Iosevka NFP"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: if (root.adapter) root.adapter.discovering = !root.adapter.discovering
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 4
            model: root.adapter ? root.adapter.devices : null

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: (!search.text || (modelData.name || modelData.deviceName).toLowerCase().includes(search.text.toLowerCase())) ? 56 : 0
                visible: height > 0
                radius: 0
                color: modelData.connected ? Colors.surfaceAlt : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 8
                    spacing: 8
                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2
                        Text { text: modelData.name || modelData.deviceName; color: Colors.text; font.family: "Iosevka NFP"; font.pixelSize: 14; elide: Text.ElideRight }
                        Text {
                            text: modelData.connected ? "Connected" : (modelData.paired ? "Paired" : "Available")
                            color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 12
                        }
                    }
                    Text {
                        text: modelData.connected ? "DISCONNECT" : (modelData.paired ? "CONNECT" : "PAIR")
                        color: Colors.accent
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        TapHandler {
                            onTapped: {
                                if (modelData.connected) modelData.disconnect()
                                else if (modelData.paired) modelData.connect()
                                else modelData.pair()
                            }
                        }
                    }
                    Text {
                        text: "FORGET"
                        visible: modelData.paired
                        color: Colors.muted
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        TapHandler { onTapped: modelData.forget() }
                    }
                }
            }
        }

        Text { text: "Pairing support depends on the device and BlueZ."; color: Colors.muted; font.family: "Iosevka NFP"; font.pixelSize: 12 }
    }
    Keys.onEscapePressed: root.visible = false
}
