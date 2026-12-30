import QtQuick
import Quickshell
import Quickshell.Services.Notifications

QtObject {
    id: root

    property var history: []
    signal received(var notification)

    property var server: NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: false
        imageSupported: false
        actionsSupported: true

        onNotification: notification => {
            notification.tracked = true
            const record = {
                appName: notification.appName,
                summary: notification.summary,
                body: notification.body
            }
            const next = [record, ...root.history]
            if (next.length > 100)
                next.length = 100
            root.history = next
            root.received(notification)
        }
    }

    property alias trackedNotifications: server.trackedNotifications

    function dismissAll() {
        const current = []
        for (let i = 0; i < server.trackedNotifications.length; ++i)
            current.push(server.trackedNotifications.get(i))
        for (const notification of current)
            notification.dismiss()
    }

    function clearHistory() {
        dismissAll()
        history = []
    }

    function removeFromHistory(record) {
        history = history.filter(item => item !== record)
    }
}
