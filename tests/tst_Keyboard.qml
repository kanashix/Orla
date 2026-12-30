import QtQuick
import QtTest
import org.kde.ki18n as Ki
import "../br.local.orla.dates/contents/ui" as Dates
import "../br.local.orla.music/contents/ui" as Music

TestCase {
    name: "OrlaKeyboard"
    visible: true; when: windowShown
    width: 480; height: 520
    Dates.CalendarView {
        id: view
        anchors.fill: parent
        today: new Date(2026, 11, 15)
    }
    Music.Words {
        id: words
        anchors.fill: parent
        visible: editing
    }
    function init() {
        words.editing = false
        view.page = 0
        view.resetToday()
        view.sectionBar.focusCurrent()
    }
    Item {
        id: left
        width: 36; height: 36
        Keys.onPressed: event => first.panelKey(event)
    }
    Item {
        id: right
        x: 64; width: 36; height: 36
        Keys.onPressed: event => second.panelKey(event)
    }
    Dates.OrlaPopup {
        id: first
        visualParent: left
        mainItem: Loader { width: 160; height: 120 }
    }
    Music.OrlaPopup {
        id: second
        visualParent: right
        mainItem: Loader { width: 160; height: 120 }
    }
    function test_bar() {
        left.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_Right)
        verify(right.activeFocus)
        keyClick(Qt.Key_Home)
        verify(left.activeFocus)
        keyClick(Qt.Key_End)
        verify(right.activeFocus)
        keyClick(Qt.Key_Left)
        verify(left.activeFocus)
        keyClick(Qt.Key_Return)
        tryCompare(first, "visible", true)
        first.closeByKey()
        tryCompare(first, "visible", false)
        verify(left.focus)
        view.Window.window.requestActivate()
        tryCompare(view.Window.window, "active", true)
    }
    function test_holidayFocusThroughLastRow() {
        view.sectionBar.itemAt(1).Accessible.pressAction()
        tryCompare(view, "page", 1)
        waitForRendering(view, 500)
        for (const event of view.upcoming) {
            keyClick(Qt.Key_Tab)
            const row = view.Window.window.activeFocusItem
            verify(row.Accessible.name.startsWith(event.name), event.name + " recebeu " + row.Accessible.name)
            compare(row.modelData.serial, event.serial)
        }
    }
    function test_screenReaderTabs() {
        const months = view.sectionBar.itemAt(0)
        const holidays = view.sectionBar.itemAt(1)
        compare(holidays.Accessible.role, Accessible.PageTab)
        compare(holidays.Accessible.name, Ki.KI18n.i18nd("orla", "Holidays"))
        verify(months.Accessible.selected && !holidays.Accessible.selected)
        holidays.Accessible.pressAction()
        compare(view.page, 1)
        verify(holidays.activeFocus)
        verify(holidays.Accessible.selected && !months.Accessible.selected)
        holidays.Accessible.pressAction()
        compare(view.page, 1)
    }
    function test_sections() {
        keyClick(Qt.Key_Right)
        compare(view.page, 1)
        verify(view.sectionBar.itemAt(1).activeFocus)
        keyClick(Qt.Key_Tab, Qt.ControlModifier)
        compare(view.page, 2)
        keyClick(Qt.Key_Tab, Qt.ControlModifier)
        compare(view.page, 0)
        keyClick(Qt.Key_Backtab, Qt.ControlModifier | Qt.ShiftModifier)
        compare(view.page, 2)
        keyClick(Qt.Key_2, Qt.ControlModifier)
        compare(view.page, 1)
        keyClick(Qt.Key_Home)
        compare(view.page, 0)
        keyClick(Qt.Key_End)
        compare(view.page, 2)
    }
    function test_leaveGrid() {
        for (const page of [0, 2]) {
            view.page = page
            view.sectionBar.focusCurrent()
            for (let i = 0; i < (page === 0 ? 4 : 3); ++i) keyClick(Qt.Key_Tab)
            verify(view.Window.window.activeFocusItem.chosen)
            keyClick(Qt.Key_Left)
            verify(!view.Window.window.activeFocusItem.chosen)
            keyClick(Qt.Key_Tab)
            verify(view.sectionBar.itemAt(page).activeFocus)
        }
    }
    function test_calendarGrid() {
        for (let i=0; i<4; ++i) keyClick(Qt.Key_Tab)
        const first = view.Window.window.activeFocusItem
        verify(first.chosen)
        keyClick(Qt.Key_Right)
        keyClick(Qt.Key_Down)
        compare(view.selected.getDate(), 15)
        keyClick(Qt.Key_Return)
        compare(view.selected.getDate(), 23)
        keyClick(Qt.Key_Left)
        keyClick(Qt.Key_Space)
        compare(view.selected.getDate(), 22)
    }
    function test_multiline() {
        words.editing = true
        words.input = ""
        const editor = findChild(words, "lyricsEditor")
        editor.forceActiveFocus(Qt.TabFocusReason)
        keyClick(Qt.Key_A)
        keyClick(Qt.Key_Space)
        keyClick(Qt.Key_Return)
        compare(words.input, "a \n")
        keyClick(Qt.Key_Tab)
        verify(!editor.activeFocus)
        compare(words.input, "a \n")
    }
}
