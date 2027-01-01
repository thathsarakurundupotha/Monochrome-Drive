import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Colors 1.0

AnimatedFloatingWindow {
    id: root
    visible: false
    title: "Control Center"
    width: 480
    height: 470
    color: "transparent"

    onClosed: root.visible = false

    readonly property string scriptPath: "/home/thathsara/.config/quickshell/monochrome/scripts/toggle-autolock.sh"
    property bool autoLockEnabled: false

    Process {
        id: autoLockStatusProc
        command: ["bash", "-c", "cat \"$HOME/.local/state/monochrome/autolock\" 2>/dev/null || echo 0"]
        stdout: SplitParser {
            onRead: (line) => root.autoLockEnabled = (line.trim() === "1")
        }
    }

    Process {
        id: autoLockToggleProc
        onExited: autoLockStatusProc.running = true
    }

    Process {
        id: powerProc
    }

    Timer {
        id: focusTimer
        interval: 100
        repeat: true
        property int tries: 0
        onTriggered: {
            root.forceActiveFocus()
            tries++
            if (tries >= 4) {
                repeat = false
                tries = 0
            }
        }
    }

    onVisibleChanged: {
        focusTimer.tries = 0
        if (visible) {
            focusTimer.restart()
            autoLockStatusProc.running = true
        } else {
            focusTimer.stop()
        }
    }

    function refreshAutoLockStatus() {
        autoLockStatusProc.running = true
    }

    function toggleAutoLock() {
        autoLockToggleProc.command = ["bash", root.scriptPath, "toggle"]
        autoLockToggleProc.running = true
    }

    function runPower(action) {
        let cmd = null
        if (action === "shutdown") cmd = ["loginctl", "poweroff"]
        else if (action === "suspend") cmd = ["loginctl", "suspend"]
        else if (action === "hibernate") cmd = ["loginctl", "hibernate"]
        else if (action === "lock") cmd = ["hyprlock"]
        if (!cmd)
            return
        powerProc.command = cmd
        powerProc.running = true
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
        spacing: 14

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text {
                    text: "CONTROL CENTER"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 17
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.5
                }
                Text {
                    text: "MONOCHROME"
                    color: Colors.muted
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                }
            }
            Item { Layout.fillWidth: true }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.surfaceAlt
        }

        Text {
            text: "POWER"
            color: Colors.muted
            font.family: "Iosevka NFP"
            font.pixelSize: 14
            font.letterSpacing: 1.2
        }

        GridLayout {
            Layout.fillWidth: true
            columns: 2
            columnSpacing: 8
            rowSpacing: 8

            Repeater {
                model: [
                    { action: "shutdown", icon: "power_settings_new", label: "SHUTDOWN" },
                    { action: "suspend", icon: "bedtime", label: "SUSPEND" },
                    { action: "hibernate", icon: "battery_unknown", label: "HIBERNATE" },
                    { action: "lock", icon: "lock", label: "LOCK" }
                ]
                delegate: PowerButton {
                    action: modelData.action
                    icon: modelData.icon
                    label: modelData.label
                    onActivated: root.runPower(action)
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Colors.surfaceAlt
        }

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text {
                    text: "AUTOLOCK"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 14
                    font.weight: Font.DemiBold
                    font.letterSpacing: 1.2
                }
                Text {
                    text: "Lock after 5 minutes idle"
                    color: Colors.muted
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                }
            }
            Item { Layout.fillWidth: true }
            Rectangle {
                width: 70
                height: 24
                radius: 4
                color: root.autoLockEnabled ? Colors.surfaceAlt : Colors.bg
                border.width: 1
                border.color: Colors.surfaceAlt

                Text {
                    anchors.centerIn: parent
                    text: root.autoLockEnabled ? "ON" : "OFF"
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 14
                    font.weight: Font.Medium
                }

                TapHandler {
                    onTapped: root.toggleAutoLock()
                }
            }
        }

        Text {
            text: "Managed by hypridle"
            color: Colors.muted
            font.family: "Iosevka NFP"
            font.pixelSize: 13
        }

        Item { Layout.fillHeight: true }
    }

    Keys.onEscapePressed: root.close()
}
