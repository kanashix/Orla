import QtQuick
import "style"
import Qt5Compat.GraphicalEffects
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore

Item {
    id: glass
    transformOrigin: Item.Top
    readonly property var paper: Plasmoid.containment?.wallpaperGraphicsObject ?? null
    readonly property bool available: !!paper && !!glass.Window.window && paper.width > 0 && paper.height > 0 && paper.Window.window === glass.Window.window
    property rect sample
    function align() {
        if (!available) return
        const pos = mapToItem(paper, 0, 0)
        sample = Qt.rect(pos.x-32,pos.y-32,width+64,height+64)
    }
    onAvailableChanged: Qt.callLater(align)
    onWidthChanged: Qt.callLater(align)
    onHeightChanged: Qt.callLater(align)
    Timer {
        interval: Plasmoid.containment?.corona?.editMode ? 32 : 1000
        repeat: true
        running: glass.visible && glass.available
        triggeredOnStart: true
        onTriggered: glass.align()
    }
    ShaderEffectSource {
        id: region
        sourceItem: glass.available ? glass.paper : null
        sourceRect: glass.sample
        textureSize: Qt.size(Math.max(1,Math.round((glass.width+64)/3)),Math.max(1,Math.round((glass.height+64)/3)))
        visible: false
        smooth: true
        width: glass.width+64
        height: glass.height+64
    }
    Item {
        id: blurred
        anchors.fill: parent
        visible: false
        clip: true
        FastBlur {
            x: -32; y: -32
            width: region.width; height: region.height
            source: region
            radius: 60
        }
    }
    Rectangle { id: shape; anchors.fill: parent; radius: Orla.panelRadius; visible: false }
    OpacityMask {
        anchors.fill: parent
        visible: glass.available
        source: blurred
        maskSource: shape
    }
    OrlaSurface {
        panelSurface: true
        anchors.fill: parent
        radius: Orla.panelRadius
        color: Orla.glass
        Behavior on color { ColorAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
    }
}
