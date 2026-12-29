import QtQuick
import QtQuick.Templates as T

Repeater {
    id: sections
    required property int current
    property bool vertical: false
    function focusCurrent() {
        itemAt(Math.max(0, current))?.forceActiveFocus(Qt.TabFocusReason)
    }
    function handle(event) {
        const active = sections.Window.window?.activeFocusItem
        const key = event.key
        const mods = event.modifiers & ~Qt.KeypadModifier
        if (!mods && (key === Qt.Key_Return || key === Qt.Key_Enter) && active instanceof T.AbstractButton) {
            event.accepted = true
            if (!event.isAutoRepeat && active.enabled && active.visible) active.click()
            return
        }
        let target = -1
        if (mods === Qt.ControlModifier && key >= Qt.Key_1 && key <= Qt.Key_9) {
            target = key - Qt.Key_1
        } else if ((mods & ~Qt.ShiftModifier) === Qt.ControlModifier && (key === Qt.Key_Tab || key === Qt.Key_Backtab)) {
            const back = key === Qt.Key_Backtab || (mods & Qt.ShiftModifier)
            target = current < 0 ? (back ? count - 1 : 0) : (current + (back ? -1 : 1) + count) % count
        } else if (!mods) {
            let index = 0
            while (index < count && itemAt(index) !== active) ++index
            if (index === count) return
            if (key === Qt.Key_Home) target = 0
            if (key === Qt.Key_End) target = count - 1
            if (key === (vertical ? Qt.Key_Up : Qt.Key_Left)) target = (index + count - 1) % count
            if (key === (vertical ? Qt.Key_Down : Qt.Key_Right)) target = (index + 1) % count
        }
        if (target < 0 || target >= count) return
        const button = itemAt(target) as T.AbstractButton
        if (!button?.enabled || !button.visible) return
        event.accepted = true
        if (target !== current) button.click()
        button.forceActiveFocus(Qt.TabFocusReason)
    }
}
