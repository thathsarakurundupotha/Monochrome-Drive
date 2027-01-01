import QtQuick
import QtQuick.Layouts
import qs.Colors 1.0

Rectangle {
    id: root
    property string icon: "power_settings_new"
    property string label: "POWER"
    property string action: ""
    signal activated(string action)

    Layout.fillWidth: true
    Layout.preferredHeight: 78
    color: hovered ? "#26262a" : Colors.bg
    border.width: 1
    border.color: hovered ? Colors.accent : Colors.surfaceAlt

    property bool hovered: false

    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 12
        text: root.icon
        color: Colors.accent
        font.family: "Material Symbols Rounded"
        font.pixelSize: 22
        horizontalAlignment: Text.AlignHCenter
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottomMargin: 12
        text: root.label
        color: Colors.text
        font.family: "Iosevka NFP"
        font.pixelSize: 12
        font.weight: Font.DemiBold
        font.letterSpacing: 1.2
        horizontalAlignment: Text.AlignHCenter
    }

    MouseArea {
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onEntered: root.hovered = true
        onExited: root.hovered = false
        onClicked: root.activated(root.action)
    }
}
