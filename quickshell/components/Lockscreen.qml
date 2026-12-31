import QtQuick
import Quickshell.Io
import QtQuick.Controls
import QtQuick.Layouts
import qs.Colors 1.0

// Minimalist lock overlay content. shell.qml places one of these inside a
// fullscreen PanelWindow per monitor; the primary monitor receives focus.
// The typed password is verified with pam-cli (PAM service "login"); only a
// correct password unlocks. pam-cli must be installed setuid root (see
// pam-cli/install.sh) because it needs to read /etc/shadow.
Item {
    id: root
    anchors.fill: parent

    property bool locked: false
    property bool isPrimary: false

    property bool pamAvailable: false
    property bool verifying: false
    property string authError: ""
    property string pendingPassword: ""

    property var currentTime: new Date()

    Timer {
        interval: 1000
        repeat: true
        running: true
        onTriggered: root.currentTime = new Date()
    }

    // Confirm pam-cli is installed and executable.
    Process {
        id: pamCheck
        command: ["/bin/sh", "-c", "test -x /usr/local/bin/pam-cli"]
        onExited: (code, status) => root.pamAvailable = (code === 0)
    }

    // Verify the password via pam-cli (PAM), fed over stdin so the secret
    // never appears in the process arguments.
    Process {
        id: authProc
        stdinEnabled: true
        command: ["/usr/local/bin/pam-cli"]
        onStarted: authProc.write(root.pendingPassword + "\n")
        onExited: (code, status) => {
            root.verifying = false
            if (code === 0) {
                root.authError = ""
                root.unlockRequested()
            } else {
                root.authError = "Incorrect password"
                passwordInput.text = ""
                passwordInput.forceActiveFocus()
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: Colors.bg
    }

    ColumnLayout {
        anchors.centerIn: parent
        width: parent.width
        spacing: 16

        Text {
            width: parent.width
            text: root.currentTime.toLocaleTimeString(Qt.locale(), "HH:mm")
            font.pixelSize: 64
            font.weight: Font.Light
            color: Colors.text
            horizontalAlignment: Text.AlignHCenter
        }

        Text {
            width: parent.width
            text: root.currentTime.toLocaleDateString(Qt.locale(), "dddd, MMMM d, yyyy")
            font.pixelSize: 15
            color: Colors.muted
            horizontalAlignment: Text.AlignHCenter
        }

        Item { height: 12 }

        ColumnLayout {
            width: 300
            Layout.alignment: Qt.AlignHCenter
            spacing: 8

            Rectangle {
                width: parent.width
                height: 44
                radius: 10
                color: Colors.surface
                border.width: 1
                border.color: Colors.accent

                TextField {
                    id: passwordInput
                    anchors.fill: parent
                    anchors.margins: 12
                    color: Colors.text
                    font.family: "Iosevka NFP"
                    font.pixelSize: 15
                    echoMode: TextInput.Password
                    passwordCharacter: "•"
                    placeholderText: "Password"
                    placeholderTextColor: Colors.muted
                    background: null
                    focus: root.locked && root.isPrimary
                    readOnly: root.verifying
                    onAccepted: {
                        if (root.verifying)
                            return
                        if (!root.pamAvailable) {
                            root.authError = "Authentication tool not installed"
                            return
                        }
                        root.verifying = true
                        root.authError = ""
                        root.pendingPassword = passwordInput.text
                        authProc.running = true
                    }
                }
            }

            Text {
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                font.family: "Iosevka NFP"
                font.pixelSize: 12
                color: Colors.error
                text: root.authError
                visible: root.authError !== ""
            }
        }
    }

    Text {
        anchors.bottom: parent.bottom
        anchors.bottomMargin: 28
        anchors.horizontalCenter: parent.horizontalCenter
        text: "Enter password"
        font.family: "Iosevka NFP"
        font.pixelSize: 12
        color: Colors.muted
    }

    signal unlockRequested()

    Connections {
        target: root
        function onLockedChanged() {
            if (root.locked && root.isPrimary)
                passwordInput.forceActiveFocus()
        }
    }
}