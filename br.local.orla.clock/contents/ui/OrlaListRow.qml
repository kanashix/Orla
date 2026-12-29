import QtQuick
import "style"

OrlaSurface {
    property bool chosen: false
    property bool highlighted: false
    readonly property color foreground: chosen ? Orla.inverse : Orla.ink
    readonly property color secondary: chosen ? Orla.inverse : Orla.secondary
    property ListView viewport
    // Fit complete rows at rest while retaining the same gap at every panel size.
    implicitHeight: {
        if (!viewport || viewport.height < 56) return 56
        const span = viewport.height + viewport.spacing
        const count = Math.max(1, Math.floor(span / (56 + viewport.spacing)))
        return span / count - viewport.spacing
    }
    radius: Orla.cornerRadius
    color: Orla.action(chosen, highlighted)
    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
}
