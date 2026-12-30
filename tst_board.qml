import QtQuick
import QtTest
import org.kde.ki18n as Ki

Item {
    width:744; height:372
    Board { id:panel; opened:true }
    ListModel {
        id: testFeed
        property int unreadNotificationsCount: 0
        property var lastRead
        function data(idx, role) { return get(idx.row).notificationId }
        function close(idx) { remove(idx.row) }
    }
    TestCase {
        name:"Desktop"
        when:windowShown
        function test_unreadBadge() {
            const history = findChild(panel, "notificationHistory")
            const badge = findChild(panel, "bellBadge")
            const original = history.feed
            try {
                history.feed = testFeed
                testFeed.lastRead = 1
                testFeed.unreadNotificationsCount = 105
                compare(panel.unread, 105)
                verify(panel.unreadText.includes("105"))
                verify(badge.visible)
                compare(badge.children[0].text, "99+")
                panel.launch("audio")
                wait(10)
                compare(testFeed.lastRead, 1)
                testFeed.unreadNotificationsCount = 1
                compare(badge.children[0].text, "1")
                panel.launch("notifications")
                tryVerify(() => testFeed.lastRead === undefined)
                testFeed.unreadNotificationsCount = 0
                verify(!badge.visible)
            } finally {
                panel.launch("")
                history.feed = original
                testFeed.unreadNotificationsCount = 0
            }
        }
        function test_dismissNotifications() {
            const history = findChild(panel, "notificationHistory")
            const original = history.feed
            try {
                history.feed = testFeed
                testFeed.append({notificationId: 10, summary: "A"})
                testFeed.append({notificationId: 20, summary: "B"})
                panel.launch("notifications")
                tryVerify(() => history.itemAtIndex(1) !== null)
                findChild(history.itemAtIndex(1), "dismissNotification").click()
                compare(testFeed.count, 1)
                compare(testFeed.get(0).notificationId, 10)
                const clear = findChild(panel, "clearNotifications")
                clear.click()
                findChild(panel, "cancelClear").click()
                compare(testFeed.count, 1)
                clear.click()
                testFeed.insert(0, {notificationId: 30, summary: "C"})
                findChild(panel, "confirmClear").click()
                compare(testFeed.count, 1)
                compare(testFeed.get(0).notificationId, 30)
                history.forceActiveFocus()
                history.currentIndex = 0
                keyClick(Qt.Key_Delete)
                compare(testFeed.count, 0)
                verify(!clear.enabled)
            } finally {
                panel.launch("")
                history.feed = original
                testFeed.clear()
            }
        }
        function test_notifications() {
            const history = findChild(panel, "notificationHistory")
            verify(history)
            try {
                panel.launch("notifications")
                tryCompare(history, "visible", true)
                const feed = history.model
                const clear = findChild(panel, "clearNotifications")
                verify(clear.visible)
                compare(clear.enabled, history.count > 0)
                if (!history.count) {
                    history.requestClear()
                    verify(!history.confirming)
                }
                verify(feed.showExpired && feed.showAddedDuringInhibition)
                compare(history.plain("<html>Olá<br/>A &amp; B &#33;<img src='test'/></html>"), "Olá\nA & B !")
                panel.launch("")
                compare(history.model, null)
                panel.launch("notifications")
                compare(history.model, feed)
            } finally {
                panel.launch("")
            }
        }
        function test_theme() {
            verify(panel.face.length>0)
            verify(panel.color.a<1 && panel.color.a>0)
            fuzzyCompare(panel.color.a, panel.tones.tintOpacity, 0.003)
            verify(panel.dark ? panel.ink.hslLightness>panel.color.hslLightness : panel.ink.hslLightness<panel.color.hslLightness)
            verify(findChild(panel,"systemSettings")!==null)
        }
        function test_monitorLabels() {
            const screens = [{name:"DP-2",model:" Portrait "},{name:"DP-1",model:"Wide"}]
            compare(panel.monitorLabel("DP-1", screens), "DP-1 · Wide")
            compare(panel.monitorLabel("DP-2", screens), "DP-2 · Portrait")
            compare(panel.monitorLabel("DP-1", []), "DP-1")
            compare(panel.monitorLabel("DP-1", [{name:"DP-1",model:" "}]), "DP-1")
            compare(panel.monitorLabel("DP-1", [{name:"DP-1",model:"DP-1"}]), "DP-1")
        }
        function test_hotplug() {
            const outputs = [{name:"eDP-1",model:"Internal"}, {name:"HDMI-A-1",model:"Wide"}, {name:"DP-3",model:"Wide"}]
            const list = findChild(panel, "displayList")
            try {
                panel.launch("displays")
                for (const count of [1, 2, 3, 0, 2]) {
                    panel.screens = outputs.slice(0, count)
                    tryCompare(list, "count", count)
                    compare(panel.quickCount, count <= 2 ? count : 0)
                    for (let i=0; i<count; ++i) {
                        const slider = list.itemAt(i)
                        compare(slider.key, "brightness:" + outputs[i].name)
                        verify(slider.controlName.includes(outputs[i].model))
                    }
                }
                panel.screens = outputs.slice(0,2).reverse()
                compare(list.itemAt(0).key, "brightness:HDMI-A-1")
            } finally {
                panel.screens = Qt.binding(() => Qt.application.screens)
                panel.launch("")
            }
        }
        function test_manyDisplaysKeyboard() {
            const list = findChild(panel, "displayList")
            try {
                panel.screens = Array.from({length: 5}, (_, i) => ({name:"Test-" + i}))
                waitForRendering(panel)
                wait(panel.duration + 32)
                mouseClick(panel, 560, 320)
                compare(panel.page, "displays")
                tryCompare(list, "count", 5)
                for (let i = 0; i < 5; ++i) list.itemAt(i).actual = i * 20
                wait(250)
                list.itemAt(0).forceActiveFocus()
                for (let i = 1; i < 5; ++i) {
                    keyClick(Qt.Key_Tab)
                    tryCompare(list.itemAt(i), "activeFocus", true)
                }
                const last = list.itemAt(4)
                tryVerify(() => last.mapToItem(panel, 0, last.height).y <= panel.height)
            } finally {
                panel.screens = []
                panel.screens = Qt.binding(() => Qt.application.screens)
                panel.launch("")
            }
        }
        function test_headerFocus() {
            const settings = findChild(panel,"systemSettings")
            const appearance = settings.nextItemInFocusChain(false)
            const lock = settings.nextItemInFocusChain(true)
            compare(appearance.hint, Ki.KI18n.i18nd("orla", "Orla appearance"))
            compare(lock.hint, Ki.KI18n.i18nd("orla", "Lock session"))
            compare(lock.nextItemInFocusChain(true).hint, Ki.KI18n.i18nd("orla", "Power options"))
        }
        function test_mouseChoices() {
            const devices = Array.from({length: 6}, (_, i) => ({
                name: "Mouse " + i, id: "input" + i, speed: 40 + i, natural: false
            }))
            try {
                panel.devices = devices
                panel.launch("mouse")
                const selector = findChild(panel, "mouseSelector")
                const menu = findChild(panel, "mouseMenu")
                wait(250)
                mouseClick(selector)
                tryCompare(menu, "visible", true)
                compare(menu.Accessible.name, Ki.KI18n.i18nd("orla", "Pointing devices"))
                verify(menu.currentItem.checked && menu.currentItem.Accessible.checked)
                keyClick(Qt.Key_Down)
                compare(menu.currentIndex, 1)
                verify(!menu.currentItem.checked && !menu.currentItem.Accessible.checked)
                compare(menu.currentItem.menuFocus, true)
                keyClick(Qt.Key_Return)
                compare(panel.mouse.id, "input1")
                verify(!menu.visible && selector.activeFocus)
                panel.devices = devices.slice().reverse()
                compare(panel.mouseIndex, 4)
                keyClick(Qt.Key_Space)
                tryCompare(menu, "visible", true)
                compare(menu.currentIndex, 4)
                verify(menu.currentItem.checked && menu.currentItem.Accessible.checked)
                keyClick(Qt.Key_Up)
                keyClick(Qt.Key_Escape)
                compare(panel.mouse.id, "input1")
                verify(!menu.visible && selector.activeFocus)
                mouseClick(selector)
                tryCompare(menu, "visible", true)
                menu.positionViewAtBeginning()
                wait(50)
                mouseClick(menu, 64, 24)
                tryCompare(menu, "visible", false)
                compare(panel.mouse.id, "input5")
                mouseClick(selector)
                panel.devices = [devices[0]]
                tryCompare(menu, "visible", false)
                verify(!selector.enabled)
                compare(panel.mouse.id, "input0")
            } finally {
                panel.devices = Qt.binding(() => panel.p.mice || [])
                panel.launch("")
            }
        }
        function test_routes() {
            tryVerify(function(){return panel.s.volume>=0 && panel.s.displaysReady},5000)
            for (const screen of panel.screens) {
                const value = panel.s["brightness:" + screen.name]
                verify(Number.isInteger(value) && value >= -1 && value <= 100)
            }
            const routes=[[48,46,"audio"],[48,102,"mouse"],[48,158,"keyboard"],[48,214,"notifications"],[48,270,"desktops"],[48,326,"monitor"],
                [196,138,"network"],[412,138,"displays"],[628,138,"dark"],[196,238,"night"],[412,238,"awake"],[628,238,"mic"],
                [648,48,"lock"],[528,48,"settings"],[704,48,"power"]]
            for (const [x,y,key] of routes) {
                mouseClick(panel,x,y)
                compare(panel.page,key)
                wait(140)
                if (key==="mouse") tryVerify(function(){return panel.p.mice?.length>0},1500)
                if (key==="keyboard") tryVerify(function(){return panel.p.layouts?.length>0},1500)
                if (key==="desktops") tryVerify(function(){return panel.p.desktops?.length>0},1500)
                if (key==="notifications") tryVerify(function(){return panel.p.quiet!==undefined},1500)
                if (key==="power") {
                    mouseClick(panel,300,270)
                    compare(panel.confirm,"shutdown")
                    wait(90)
                    mouseClick(panel,200,213)
                    compare(panel.confirm,"")
                }
                mouseClick(panel,120,40)
                compare(panel.page,"")
            }
        }
    }
}
