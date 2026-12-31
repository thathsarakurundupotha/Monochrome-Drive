import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Colors 1.0

Rectangle {
    id: root
    property string heading: "MANAGER"
    property string subheading: ""
    property alias content: body.data
    property alias searchText: search.text
    signal closeRequested()

    width: 520
    height: 560
    radius: 0
    color: Colors.bg
    border.width: 1
    border.color: Colors.surfaceAlt

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 13

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text {
                    text: root.heading
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.4
                }
                Text {
                    text: root.subheading
                    color: Colors.muted
                    font.family: "Iosevka NFP"
                    font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "ESC"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 12
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 40
            radius: 0
            color: Colors.bg
            border.width: 1
            border.color: search.activeFocus ? Colors.accent : Colors.surfaceAlt

            TextField {
                id: search
                anchors.fill: parent
                leftPadding: 11
                rightPadding: 11
                placeholderText: "Filter..."
                placeholderTextColor: Colors.muted
                color: Colors.text
                selectionColor: Colors.accent
                selectedTextColor: Colors.bg
                background: null
                font.family: "Iosevka NFP"
                font.pixelSize: 15
                Keys.onEscapePressed: root.closeRequested()
            }
        }

        Item {
            id: body
            Layout.fillWidth: true
            Layout.fillHeight: true
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.surfaceAlt
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "MONOCHROME"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 11
                font.letterSpacing: 1.2
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "↑ ↓  SELECT     ENTER  APPLY"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 11
            }
        }
    }
}
