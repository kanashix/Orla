import QtQuick
import QtQuick.Layouts
import "style"

StackLayout {
    id: pages
    property int lastPage: 0
    transform: Translate { id: offset }
    function settle() {
        movement.stop()
        offset.x = 0
        opacity = 1
    }
    function reveal(delta) {
        if (!delta) return
        if (!visible || !Orla.duration) {
            settle()
            return
        }
        movement.stop()
        slide.from = delta > 0 ? Orla.gap : -Orla.gap
        movement.start()
    }
    onVisibleChanged: if (!visible) settle()
    onCurrentIndexChanged: {
        reveal(currentIndex - lastPage)
        lastPage = currentIndex
    }
    Connections {
        target: Orla
        function onDurationChanged() { if (!Orla.duration) pages.settle() }
    }
    ParallelAnimation {
        id: movement
        NumberAnimation { id: slide; target: offset; property: "x"; to: 0; duration: Orla.duration; easing.type: Easing.OutCubic }
        NumberAnimation { target: pages; property: "opacity"; from: 0.48; to: 1; duration: Orla.duration; easing.type: Easing.OutCubic }
    }
}
