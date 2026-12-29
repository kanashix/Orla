import QtQuick
import org.kde.plasma.core as Core

Core.Dialog {
    id: popup
    objectName: "OrlaPopup"
    type: Core.Dialog.AppletPopup
    flags: Qt.FramelessWindowHint | Qt.WindowStaysOnTopHint | Qt.Tool
    visible: false
    // Keep the Wayland surface mapped until the last frame of the exit.
    hideOnWindowDeactivate: false
    property int motionDuration: 0
    property color themeBase
    // Plasma can clear a mapped dialog's blur region when it reloads the theme.
    onThemeBaseChanged: if (visible && !exiting) polish.restart()
    property real progress: 0
    property bool exiting: false
    readonly property int shadowMargin: 8
    property Item body: mainItem
    // The panel scales around its top centre, leaving the shadow outside the blur.
    readonly property rect blurBounds: {
        if (!body) return Qt.rect(0, 0, 0, 0)
        const w = body.width * body.scale
        return Qt.rect(body.x + (body.width - w) / 2, body.y, w, body.height * body.scale)
    }
    onBlurBoundsChanged: if (visible && progress > 0) refreshBlur()
    readonly property var face: body instanceof Loader ? (body as Loader).item : body
    property Item trigger: visualParent
    property bool keyboardOpen: false
    property bool restoreTrigger: false

    function activateByKey() {
        if (visible && !exiting) closeByKey()
        else {
            keyboardOpen = true
            toggle()
        }
    }
    function panelKey(event) {
        if (event.modifiers & ~Qt.KeypadModifier) return
        const key = event.key
        if ([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space, Qt.Key_Down].includes(key)) {
            event.accepted = true
            if (event.isAutoRepeat) return
            if (visible && !exiting && key === Qt.Key_Down) face?.sectionBar?.focusCurrent()
            else activateByKey()
            return
        }
        if (!group.parent || ![Qt.Key_Left, Qt.Key_Right, Qt.Key_Home, Qt.Key_End].includes(key)) return
        const peers = Array.from(group.parent.children).filter(peer =>
            peer.objectName === group.objectName && peer.button?.visible && peer.button.enabled)
        const position = peer => peer.button.mapToItem(group.parent, 0, 0)
        peers.sort((a,b) => group.parent.width >= group.parent.height
            ? position(a).x - position(b).x : position(a).y - position(b).y)
        const index = peers.indexOf(group)
        if (index < 0) return
        const next = key === Qt.Key_Home ? 0 : key === Qt.Key_End ? peers.length - 1
            : (index + (key === Qt.Key_Left ? -1 : 1) + peers.length) % peers.length
        peers[next].button.forceActiveFocus(Qt.TabFocusReason)
        event.accepted = true
    }
    function closeByKey() {
        restoreTrigger = true
        dismiss()
    }
    signal prepare()
    signal refreshBlur()

    // Each applet has its own QML engine, but they share the panel's content item.
    property Item membership: Item {
        id: group
        parent: popup.visualParent?.Window.window?.contentItem ?? null
        visible: false
        objectName: "br.local.orla.panelPopup"
        readonly property Item button: popup.trigger
        property var successor: null
        function handoff(target: Item): bool {
            if (!popup.visible) return false
            successor = successor === target ? null : target
            popup.dismiss()
            return true
        }
        function open() {
            if (parent) {
                for (const peer of parent.children) {
                    if (peer !== group && peer.objectName === objectName && peer.handoff(group))
                        return
                }
            }
            popup.visible = true
        }
    }

    function toggle() {
        if (!visible) group.open()
        else if (exiting) enter()
        else dismiss()
    }
    function enter() {
        group.successor = null
        prepare()
        restoreTrigger = false
        body.forceActiveFocus()
        if (keyboardOpen) Qt.callLater(function() {
            if (popup.visible && !popup.exiting) popup.face?.sectionBar?.focusCurrent()
        })
        keyboardOpen = false
        refreshBlur()
        polish.restart()
        animateTo(1)
    }
    function dismiss() {
        if (!visible || exiting) return
        animateTo(0)
    }
    function animateTo(goal) {
        motion.stop()
        exiting = goal === 0
        const distance = Math.abs(goal-progress)
        const ms = Math.round(motionDuration * distance * (exiting ? 0.6 : 1))
        if (!ms) {
            progress = goal
            if (exiting) visible = false
            return
        }
        motion.from = progress
        motion.to = goal
        motion.duration = ms
        motion.easing.type = exiting ? Easing.InCubic : Easing.OutCubic
        motion.start()
    }
    property NumberAnimation motion: NumberAnimation {
        target: popup
        property: "progress"
        onFinished: if (popup.exiting) popup.visible = false
    }
    // Plasma clears the initial blur region when it maps a frameless popup.
    property Timer polish: Timer {
        interval: 32
        onTriggered: {
            popup.refreshBlur()
            popup.requestUpdate()
            popup.settled.restart()
        }
    }
    property Timer settled: Timer {
        interval: popup.motionDuration + 32
        onTriggered: if (popup.visible) {
            popup.refreshBlur()
            popup.requestUpdate()
        }
    }
    onActiveChanged: if (visible && !active) Qt.callLater(function() {
        if (popup.visible && !popup.active) popup.dismiss()
    })
    onMotionDurationChanged: if (motionDuration === 0 && visible && motion.running)
        animateTo(exiting ? 0 : 1)
    onVisibleChanged: {
        if (visible && mainItem) {
            enter()
        } else {
            motion.stop()
            polish.stop()
            settled.stop()
            exiting = false
            progress = 0
            const next = group.successor
            group.successor = null
            if (next && next.parent === group.parent && group.parent) next.open()
            else if (restoreTrigger && trigger?.visible && trigger.enabled) trigger.forceActiveFocus(Qt.TabFocusReason)
            restoreTrigger = false
            keyboardOpen = false
        }
    }
}
