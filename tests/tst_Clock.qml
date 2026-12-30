import QtQuick
import QtTest
import org.kde.ki18n as Ki
import "../br.local.orla.clock/contents/ui"

TestCase {
    name: "OrlaClock"
    QtObject {
        id: cfg
        property int alarmMinutes: 420
        property bool daily: false
        property double alarmAt: 0
        property int timerSeconds: 1
        property double timerEnd: 0
        property int timerLeft: 0
        property double watchStart: 0
        property double watchSaved: 0
    }
    TimeTools { id: tools; settings: cfg }
    Picker { id: picker; width: 400; height: 200; alarm: false; value: 3600 }

    when: windowShown
    visible: true
    width: 424; height: 456
    Component {
        id: view
        Dashboard { width: 392; height: 424; now: new Date(); dateText: "" }
    }
    function button(item, label) {
        if (!item.visible) return null
        if (item instanceof Pill && item.text === label) return item
        for (const child of item.children) {
            const match = button(child, label)
            if (match) return match
        }
        return null
    }
    function test_confirmation() {
        const board = createTemporaryObject(view, this, {tools: tools})
        verify(!!board)
        for (const watch of [true, false]) {
            tools.page = watch ? 2 : 3
            cfg.watchSaved = 52000
            tools.laps = [30000]
            cfg.timerLeft = 260000
            const label = watch ? Ki.KI18n.i18nd("orla", "Reset") : Ki.KI18n.i18nd("orla", "Cancel")
            wait(250)
            for (const action of ["Esc", Ki.KI18n.i18nd("orla", "Keep"), label]) {
                wait(60)
                mouseClick(button(board, label))
                tryCompare(board, "confirmation", watch ? "watch" : "timer")
                tryVerify(() => button(board, Ki.KI18n.i18nd("orla", "Keep")).activeFocus)
                wait(60)
                if (action === "Esc") keyClick(Qt.Key_Escape)
                else mouseClick(button(board, action))
                tryCompare(board, "confirmation", "")
                compare(cfg.watchSaved, watch && action === label ? 0 : 52000)
                compare(tools.laps.length, watch && action === label ? 0 : 1)
                compare(cfg.timerLeft, !watch && action === label ? 0 : 260000)
            }
        }
        tools.laps = []
        tools.page = 0
    }

    function test_readoutHierarchy() {
        const hours = picker.children.find(part => part.title === Ki.KI18n.i18nd("orla", "Hours"))
        verify(!!hours)
        const digits = hours.children.find(item => item.text === "01")
        const caption = hours.children.find(item => item.text === Ki.KI18n.i18nd("orla", "Hours"))
        verify(!!digits && !!caption)
        compare(digits.font.family, caption.font.family)
        verify(digits.font.pixelSize > caption.font.pixelSize)
        compare(digits.font.weight, Font.Bold)
        compare(caption.font.weight, Font.Normal)
    }
    SignalSpy { id: alarms; target: tools; signalName: "alarmDue" }
    SignalSpy { id: timers; target: tools; signalName: "timerDue" }

    function init() {
        cfg.daily = false
        cfg.alarmAt = 0
        cfg.watchStart = 0
        cfg.watchSaved = 0
        cfg.timerSeconds = 1
        tools.resetTimer()
        alarms.clear()
        timers.clear()
    }
    function test_rollover() {
        const today = new Date(2026,11,31,7,0)
        compare(tools.nextAlarm(today.getTime()),new Date(2027,0,1,7,0).getTime())
        compare(tools.nextAlarm(today.getTime()-1),today.getTime())
    }
    function test_daily() {
        cfg.daily = true
        cfg.alarmAt = new Date(2026,11,31,7,0).getTime()
        const stamp = new Date(2027,0,2,8,0).getTime()
        tools.tick(stamp)
        tools.tick(stamp+1)
        compare(alarms.count,1)
        compare(cfg.alarmAt,new Date(2027,0,3,7,0).getTime())
    }
    function test_background() {
        verify(!tools.viewing)
        cfg.timerEnd = cfg.alarmAt = Date.now()+150
        tryCompare(timers,"count",1,1800)
        compare(alarms.count,1)
        verify(!tools.armed && !tools.counting)
        tools.tick(Date.now()+1000)
        compare(alarms.count,1)
        compare(timers.count,1)
    }
    function test_pause() {
        cfg.timerSeconds = 0
        tools.toggleTimer()
        verify(!tools.counting)
        cfg.timerSeconds = 60
        tools.toggleTimer()
        tools.toggleTimer()
        verify(tools.paused)
        const left = cfg.timerLeft
        tools.tick(Date.now()+120000)
        compare(cfg.timerLeft,left)
        tools.toggleTimer()
        verify(tools.counting)
        tools.resetTimer()
        tools.tick(Date.now()+120000)
        compare(timers.count,0)
    }
    function test_stopwatch() {
        tools.toggleWatch()
        cfg.watchStart -= 1234
        tools.split()
        verify(tools.laps[0] >= 1234)
        tools.toggleWatch()
        const paused = tools.elapsed
        tools.tick(Date.now()+9000)
        compare(tools.elapsed,paused)
        tools.toggleWatch()
        cfg.watchStart -= 200
        tools.toggleWatch()
        verify(tools.elapsed >= paused+200)
        tools.split()
        compare(tools.elapsed,0)
        compare(tools.laps.length,0)
        compare(tools.duration(90001020,true),"25:00:01.02")
    }
}
