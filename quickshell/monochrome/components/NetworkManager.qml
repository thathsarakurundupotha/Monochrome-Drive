import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Networking

FloatingWindow {
    id: root
    visible: false
    title: "Network Manager"
    width: 560
    height: 500
    color: "transparent"

    onClosed: {
       root.visible = false
    }

    property var wifiDevices: {
        let result = []
        for (let i = 0; i < Networking.devices.length; ++i) {
            const device = Networking.devices.get(i)
            if (String(device.type).toLowerCase().includes("wifi"))
                result.push(device)
        }
        return result
    }

    property var ethernetDevices: {
        let result = []
        for (let i = 0; i < Networking.devices.length; ++i) {
            const device = Networking.devices.get(i)
            if (!device)
                continue
            const isWifi = device instanceof WifiDevice || device.type === DeviceType.Wifi
            const isWired = device instanceof WiredDevice || device.type === DeviceType.Wired
            const name = (device.name || "").toLowerCase()
            const wifiByName = /^wl|wlan/.test(name) || name.indexOf("wifi") >= 0 || name.indexOf("wireless") >= 0
            const wiredByName = /^en|eth/.test(name) || name.indexOf("ethernet") >= 0
            // Include wired devices, plus any connected device that isn't clearly wifi.
            if (isWired || wiredByName || (device.connected && !isWifi && !wifiByName))
                result.push(device)
        }
        return result
    }

    // Whether an ethernet (wired) connection is active. Prefers a wired
    // device that is connected; falls back to the global connectivity state
    // only when no wifi device is connected (so wifi alone doesn't count as
    // ethernet).
    property bool ethernetConnected: {
        for (let i = 0; i < ethernetDevices.length; ++i)
            if (ethernetDevices[i].connected)
                return true
        if (Networking.connectivity > 0) {
            for (let i = 0; i < wifiDevices.length; ++i)
                if (wifiDevices[i].connected)
                    return false
            return true
        }
        return false
    }

    property var networks: {
        let result = []
        for (const device of wifiDevices) {
            for (let i = 0; i < device.networks.length; ++i)
                result.push(device.networks.get(i))
        }
        result.sort((a, b) => (b.signalStrength || 0) - (a.signalStrength || 0))
        return result
    }

    property var pendingNetwork: null
    property string password: ""

    Rectangle { anchors.fill: parent; color: "#18181b"; radius: 0; border.width: 1; border.color: "#3f3f42" }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12

        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "NETWORK"; color: "#e5e7eb"; font.family: "Iosevka NFP"; font.pixelSize: 15; font.weight: Font.DemiBold; font.letterSpacing: 1.5 }
                Text {
                    text: {
                        for (let i = 0; i < Networking.devices.length; ++i) {
                            const d = Networking.devices.get(i)
                            if (d.connected) return d.name + " · Connected"
                        }
                        return "Not connected"
                    }
                    color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 13
                }
            }
            Item { Layout.fillWidth: true }
            Text { text: "WI-FI"; color: "#b2b2b2"; font.family: "Iosevka NFP"; font.pixelSize: 12 }
            Rectangle {
                width: 70; height: 24
                radius: 4
                color: Networking.wifiEnabled ? "#3f3f42" : "#18181b"
                border.width: 1
                border.color: "#3f3f42"
                Text {
                    anchors.centerIn: parent
                    text: Networking.wifiEnabled ? "ON" : "OFF"
                    color: "#e5e7eb"
                    font.family: "Iosevka NFP"
                    font.pixelSize: 12
                    font.weight: Font.Medium
                }
                TapHandler {
                    onTapped: Networking.wifiEnabled = !Networking.wifiEnabled
                }
            }
        }

        // Ethernet / wired connection
        RowLayout {
            Layout.fillWidth: true
            Text { text: "ETHERNET"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }
            Item { Layout.fillWidth: true }
            Text {
                text: root.ethernetConnected ? "CONNECTED" : "DISCONNECTED"
                color: root.ethernetConnected ? "#b2b2b2" : "#7a7c7d"
                font.family: "Iosevka NFP"
                font.pixelSize: 12
                TapHandler {
                    onTapped: {
                        for (const d of root.ethernetDevices)
                            if (d.connected)
                                d.disconnect()
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.preferredHeight: 46
            spacing: 3
            model: root.ethernetDevices

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: modelData.connected ? 46 : 0
                visible: height > 0
                radius: 0
                color: modelData.connected ? "#3f3f42" : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    Text {
                        Layout.fillWidth: true
                        text: modelData.name
                        color: "#e5e7eb"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 14
                        elide: Text.ElideRight
                    }
                    Text {
                        text: modelData.connected ? "CONNECTED" : "CONNECT"
                        color: "#b2b2b2"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        TapHandler {
                            onTapped: {
                                if (modelData.connected)
                                    modelData.disconnect()
                                else
                                    modelData.connect()
                            }
                        }
                    }
                }
            }
        }

        TextField {
            id: search
            Layout.fillWidth: true
            placeholderText: "Filter networks..."
            placeholderTextColor: "#7a7c7d"
            color: "#e5e7eb"
            background: Rectangle { color: "#18181b"; radius: 0; border.width: 1; border.color: search.activeFocus ? "#b2b2b2" : "#3f3f42" }
            font.family: "Iosevka NFP"
            font.pixelSize: 15
            Keys.onEscapePressed: root.visible = false
        }

        RowLayout {
            Layout.fillWidth: true
            Text { text: "AVAILABLE NETWORKS"; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12; font.letterSpacing: 1.2 }
            Item { Layout.fillWidth: true }
            Text {
                text: "REFRESH"
                color: "#b2b2b2"
                font.family: "Iosevka NFP"
                font.pixelSize: 12
                TapHandler {
                    onTapped: {
                        for (const device of root.wifiDevices)
                            device.scannerEnabled = true
                    }
                }
            }
        }

        ListView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            spacing: 3
            model: root.networks

            delegate: Rectangle {
                required property var modelData
                width: ListView.view.width
                height: (!search.text || modelData.name.toLowerCase().includes(search.text.toLowerCase())) ? 42 : 0
                visible: height > 0
                radius: 0
                color: modelData.connected ? "#3f3f42" : "transparent"

                RowLayout {
                    anchors.fill: parent
                    anchors.leftMargin: 10
                    anchors.rightMargin: 10
                    Text {
                        Layout.fillWidth: true
                        text: modelData.name
                        color: "#e5e7eb"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 14
                        elide: Text.ElideRight
                    }
                    Text {
                        text: Math.round((modelData.signalStrength || 0) * 100) + "%"
                        color: "#7a7c7d"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 12
                    }
                    Text {
                        text: modelData.connected ? "CONNECTED" : (modelData.known ? "CONNECT" : "SELECT")
                        color: "#b2b2b2"
                        font.family: "Iosevka NFP"
                        font.pixelSize: 11
                        TapHandler {
                            onTapped: {
                                if (modelData.connected) {
                                    modelData.disconnect()
                                } else if (modelData.known) {
                                    modelData.connect()
                                } else {
                                    root.pendingNetwork = modelData
                                    root.password = ""
                                }
                            }
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            visible: root.pendingNetwork !== null
            height: visible ? 104 : 0
            radius: 0
            color: "#18181b"
            border.width: 1
            border.color: "#3f3f42"
            ColumnLayout {
                anchors.fill: parent
                anchors.margins: 10
                Text { text: "Password for " + (root.pendingNetwork ? root.pendingNetwork.name : ""); color: "#e5e7eb"; font.family: "Iosevka NFP"; font.pixelSize: 13 }
                RowLayout {
                    Layout.fillWidth: true
                    TextField {
                        id: passwordField
                        Layout.fillWidth: true
                        placeholderText: "Network password"
                        echoMode: TextInput.Password
                        color: "#e5e7eb"
                        background: Rectangle { color: "#18181b"; border.width: 1; border.color: "#3f3f42"; radius: 0 }
                        onTextChanged: root.password = text
                    }
                    Text {
                        text: "CONNECT"
                        color: "#b2b2b2"
                        font.pixelSize: 12
                        TapHandler {
                            onTapped: {
                                if (root.pendingNetwork && root.password.length > 0)
                                    root.pendingNetwork.connectWithPsk(root.password)
                                root.pendingNetwork = null
                                passwordField.text = ""
                            }
                        }
                    }
                    Text {
                        text: "CANCEL"
                        color: "#7a7c7d"
                        font.pixelSize: 12
                        TapHandler { onTapped: root.pendingNetwork = null }
                    }
                }
            }
        }

        Text { text: "Ethernet connections can be connected/disconnected above."; color: "#7a7c7d"; font.family: "Iosevka NFP"; font.pixelSize: 12 }
    }
    Keys.onEscapePressed: root.visible = false
}
