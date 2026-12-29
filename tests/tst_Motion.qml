import QtQuick
import QtTest
import "../br.local.orla.clock/contents/ui" as Clock
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    id: test
    name: "OrlaMotion"
    when: windowShown
    width: 400; height: 300
    visible: true
    Item { id: bar; width: 160; height: 36 }
    Clock.OrlaPopup {
        id: panel
        visualParent: bar
        mainItem: Loader { width: 150; height: 120; opacity: panel.progress }
    }
    Music.OrlaPopup {
        id: other
        visualParent: bar
        mainItem: Loader { width: 150; height: 120 }
    }
    Clock.OrlaPopup {
        id: third
        visualParent: bar
        mainItem: Loader { width: 150; height: 120 }
    }
    Clock.Pages {
        id: pages
        anchors.fill: parent
        Item {}
        Item {}
        Item {}
    }
    function init() {
        panel.motionDuration = 240
        panel.visible = other.visible = false
    }
    function cleanup() {
        panel.visible = false
        other.visible = third.visible = false
    }
    SignalSpy { id: blurRequests; target: panel; signalName: "refreshBlur" }
    function test_blurTracksScaledPanel() {
        const item = panel.body
        const origin = item.transformOrigin
        try {
            item.transformOrigin = Item.Top
            panel.toggle()
            tryCompare(panel, "progress", 1)
            tryVerify(() => !panel.polish.running && !panel.settled.running)
            for (const scale of [0.965, 0.98, 0.97, 1]) {
                blurRequests.clear()
                item.scale = scale
                const rect = item.mapToItem(item.parent, Qt.rect(0, 0, item.width, item.height))
                fuzzyCompare(panel.blurBounds.x, rect.x, 0.01)
                fuzzyCompare(panel.blurBounds.y, rect.y, 0.01)
                fuzzyCompare(panel.blurBounds.width, rect.width, 0.01)
                fuzzyCompare(panel.blurBounds.height, rect.height, 0.01)
                verify(blurRequests.count > 0)
            }
        } finally {
            item.scale = 1
            item.transformOrigin = origin
        }
    }
    function test_themeWhileOpen() {
        panel.themeBase = "#333333"
        panel.toggle()
        tryCompare(panel, "progress", 1)
        tryVerify(() => !panel.polish.running && !panel.settled.running)
        for (const base of ["#eff0f1", "#333333"]) {
            blurRequests.clear()
            panel.themeBase = base
            tryVerify(() => blurRequests.count >= 2)
            verify(panel.visible && !panel.exiting)
            compare(panel.progress, 1)
        }
    }
    function test_reverse() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        panel.dismiss()
        verify(panel.visible && panel.exiting)
        tryVerify(()=>panel.progress < 1 && panel.progress > 0, 500)
        const progress = panel.progress
        panel.toggle()
        verify(!panel.exiting)
        compare(panel.progress,progress)
        tryCompare(panel,"progress",1)
        panel.dismiss()
        tryCompare(panel,"visible",false)
        compare(panel.progress,0)
    }
    function test_switch() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        other.motionDuration = 180
        other.toggle()
        verify(panel.exiting && panel.visible && !other.visible)
        tryCompare(other,"visible",true)
        verify(!panel.visible && other.progress < 1)
        tryCompare(other,"progress",1)
        panel.toggle()
        verify(other.exiting && !panel.visible)
        tryCompare(panel,"progress",1)
        verify(!other.visible && panel.visible)
    }
    function test_latestWins() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        panel.dismiss()
        other.toggle()
        third.toggle()
        verify(panel.visible && !other.visible && !third.visible)
        tryCompare(third,"visible",true)
        verify(!panel.visible && !other.visible)
    }
    function test_cancelSwitch() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        other.toggle()
        panel.toggle()
        verify(!panel.exiting && !other.visible)
        panel.dismiss()
        tryCompare(panel,"visible",false)
        verify(!other.visible)
    }
    function test_repeatDestination() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        other.toggle()
        other.toggle()
        tryCompare(panel,"visible",false)
        verify(!other.visible)
    }
    function test_disabled() {
        panel.motionDuration = 0
        panel.toggle()
        compare(panel.progress,1)
        panel.toggle()
        verify(!panel.visible)
        compare(panel.progress,0)
    }
    function test_disableDuringExit() {
        panel.toggle()
        tryCompare(panel,"progress",1)
        panel.dismiss()
        panel.motionDuration = 0
        verify(!panel.visible)
        compare(panel.progress,0)
    }
    function test_tabs() {
        pages.currentIndex = 1
        pages.currentIndex = 2
        pages.currentIndex = 0
        tryCompare(pages,"opacity",1)
        compare(pages.transform[0].x,0)
        pages.currentIndex = 2
        pages.visible = false
        compare(pages.opacity,1)
        compare(pages.transform[0].x,0)
        pages.visible = true
    }
}
