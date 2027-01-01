import QtQuick
import Quickshell

FloatingWindow {
    id: root

    property int animationDuration: 260
    property bool animationsEnabled: true
    property bool _isClosing: false

    function _show() {
        if (root.visible && !root._isClosing) {
            root.requestActivate()
            return
        }
        root._isClosing = false
        if (!root.animationsEnabled) {
            root.visible = true
            if (root.contentItem) {
                root.contentItem.opacity = 1
                root.contentItem.scale = 1.0
            }
            root.requestActivate()
            return
        }
        if (!root.contentItem) {
            root.visible = true
            root.requestActivate()
            return
        }
        root.visible = true
        root.contentItem.transformOrigin = Item.Center
        root.contentItem.opacity = 0
        root.contentItem.scale = 0.6
        anim.stop()
        fadeAnim.to = 1
        scaleAnim.to = 1.0
        fadeAnim.duration = root.animationDuration
        scaleAnim.duration = root.animationDuration
        fadeAnim.easing.type = Easing.OutCubic
        scaleAnim.easing.type = Easing.OutCubic
        anim.running = true
        root.requestActivate()
    }

    function _hide() {
        if (!root.visible)
            return
        if (!root.animationsEnabled) {
            if (root.contentItem) {
                root.contentItem.opacity = 1
                root.contentItem.scale = 1.0
            }
            root.visible = false
            return
        }
        if (!root.contentItem) {
            root.visible = false
            return
        }
        root._isClosing = true
        anim.stop()
        fadeAnim.to = 0
        scaleAnim.to = 0.6
        fadeAnim.duration = root.animationDuration
        scaleAnim.duration = root.animationDuration
        fadeAnim.easing.type = Easing.InCubic
        scaleAnim.easing.type = Easing.InCubic
        anim.running = true
    }

    function open() {
        _show()
    }

    function close() {
        _hide()
    }

    ParallelAnimation {
        id: anim
        onFinished: {
            if (fadeAnim.to === 0) {
                root._isClosing = false
                root.visible = false
            }
        }

        PropertyAnimation {
            id: fadeAnim
            target: root.contentItem
            property: "opacity"
        }

        PropertyAnimation {
            id: scaleAnim
            target: root.contentItem
            property: "scale"
        }
    }
}
