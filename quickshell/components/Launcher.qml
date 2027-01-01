import Quickshell
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import qs.Colors 1.0

FloatingWindow {
    id: root
    title: "Application Launcher"
    visible: false
    width: 560
    height: 500
    color: "transparent"

    onVisibleChanged: if (visible) { search.text = ""; selectedIndex = 0; root.requestActivate(); focusTimer.restart() }

    property string query: search.text
    property int selectedIndex: 0

    Timer {
        id: focusTimer
        interval: 150
        repeat: true
        property int tries: 0
        onTriggered: {
        root.requestActivate()
            search.forceActiveFocus()
            tries++
            if (search.activeFocus || tries >= 5) {
                repeat = false
                tries = 0
            }
        }
    }

    property var allApps: {
        const entries = [...DesktopEntries.applications.values]
            .filter(entry => entry.name && entry.command && entry.command.length > 0)
            .sort((a, b) => a.name.localeCompare(b.name))
        return entries
    }

    property var filteredApps: {
        const q = query.trim().toLowerCase()
        if (!q)
            return allApps
        return allApps.filter(entry => {
            const name = (entry.name || "").toLowerCase()
            const generic = (entry.genericName || "").toLowerCase()
            const comment = (entry.comment || "").toLowerCase()
            const keywords = (entry.keywords || []).join(" ").toLowerCase()
            return name.includes(q) || generic.includes(q)
                || comment.includes(q) || keywords.includes(q)
        })
    }

    function open() {
        visible = true
        search.text = ""
        selectedIndex = 0
        requestActivate()
        focusTimer.restart()
    }

    function close() {
        visible = false
    }

    function launchSelected() {
        if (selectedIndex < 0 || selectedIndex >= filteredApps.length)
            return
        filteredApps[selectedIndex].execute()
        close()
    }

    onFilteredAppsChanged: {
        selectedIndex = 0
        if (appList)
            appList.positionViewAtBeginning()
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
        border.width: 1
        border.color: Colors.surfaceAlt
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 18
        spacing: 13

        Text {
            text: "APPLICATIONS"
            color: Colors.muted
            font.family: "Iosevka NFP"
            font.pixelSize: 14
            font.letterSpacing: 2
            font.weight: Font.DemiBold
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 42
            radius: 0
            color: Colors.bg
            border.width: 1
            border.color: search.activeFocus ? Colors.accent : Colors.surfaceAlt

            TextField {
                id: search
                anchors.fill: parent
                focus: true
                leftPadding: 12
                rightPadding: 12
                placeholderText: "Search applications..."
                placeholderTextColor: Colors.muted
                color: Colors.text
                selectionColor: Colors.accent
                selectedTextColor: Colors.bg
                background: null
                font.family: "Iosevka NFP"
                font.pixelSize: 15
                onTextChanged: root.selectedIndex = 0

                Keys.onDownPressed: {
                    if (root.filteredApps.length)
                        root.selectedIndex = Math.min(root.selectedIndex + 1, root.filteredApps.length - 1)
                }
                Keys.onUpPressed: {
                    if (root.filteredApps.length)
                        root.selectedIndex = Math.max(root.selectedIndex - 1, 0)
                }
                Keys.onReturnPressed: root.launchSelected()
                Keys.onEnterPressed: root.launchSelected()
                Keys.onEscapePressed: root.close()
            }
        }

        ListView {
            id: appList
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 3
            model: root.filteredApps
            currentIndex: root.selectedIndex
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                required property var modelData
                required property int index
                width: appList.width
                height: 37
                radius: 0
                color: index === root.selectedIndex ? Colors.surfaceAlt : "transparent"

                Text {
                    anchors.fill: parent
                    anchors.leftMargin: 11
                    anchors.rightMargin: 11
                    verticalAlignment: Text.AlignVCenter
                    text: modelData.name
                    color: index === root.selectedIndex ? Colors.white : Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                    elide: Text.ElideRight
                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    onEntered: root.selectedIndex = index
                    onClicked: {
                        root.selectedIndex = index
                        root.launchSelected()
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {
                policy: ScrollBar.AsNeeded
                contentItem: Rectangle {
                    implicitWidth: 3
                    radius: 0
                    color: Colors.muted
                }
            }

            Text {
                anchors.centerIn: parent
                visible: root.filteredApps.length === 0
                text: "No applications found"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 14
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.surfaceAlt
        }

        RowLayout {
            Layout.fillWidth: true
            Text {
                text: root.filteredApps.length + " applications"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 14
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "↑ ↓ Navigate    Enter Launch    Esc Close"
                color: Colors.muted
                font.family: "Iosevka NFP"
                font.pixelSize: 11
            }
        }
    }
}
