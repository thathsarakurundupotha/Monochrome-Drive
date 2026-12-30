import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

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
    color: "#18181b"
    border.width: 1
    border.color: "#3f3f42"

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
                    color: "#e5e7eb"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.4
                }
                Text {
                    text: root.subheading
                    color: "#7a7c7d"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "ESC"
                color: "#7a7c7d"
                font.family: "Iosevka NFP"
                font.pixelSize: 12
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 40
            radius: 0
            color: "#18181b"
            border.width: 1
            border.color: search.activeFocus ? "#b2b2b2" : "#3f3f42"

            TextField {
                id: search
                anchors.fill: parent
                leftPadding: 11
                rightPadding: 11
                placeholderText: "Filter..."
                placeholderTextColor: "#7a7c7d"
                color: "#e5e7eb"
                selectionColor: "#b2b2b2"
                selectedTextColor: "#18181b"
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
            color: "#3f3f42"
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: "MONOCHROME"
                color: "#7a7c7d"
                font.family: "Iosevka NFP"
                font.pixelSize: 11
                font.letterSpacing: 1.2
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "↑ ↓  SELECT     ENTER  APPLY"
                color: "#7a7c7d"
                font.family: "Iosevka NFP"
                font.pixelSize: 11
            }
        }
    }
}
