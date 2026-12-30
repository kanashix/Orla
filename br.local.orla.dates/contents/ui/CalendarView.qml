import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls

import "Dates.js" as Dates

ColumnLayout {
    id: dashboard
    property alias sectionBar: tabs
    Keys.onPressed: event => tabs.handle(event)
    required property date today
    property date selected: today
    readonly property var locale: Qt.locale()
    readonly property int year: selected.getFullYear()
    readonly property int month: selected.getMonth()
    readonly property var holidays: (month===0?dashboard.events(year-1):[]).concat(dashboard.events(year),month===11?dashboard.events(year+1):[])
    readonly property var upcoming: dashboard.events(today.getFullYear()).concat(dashboard.events(today.getFullYear()+1)).filter(e=>e.serial>=Dates.serial(today) && e.serial<Dates.serial(today)+366)
    function events(y) {
        const dates = Dates.events(y)
        for (const event of dates) event.name = Ki.KI18n.i18nd("orla", event.name)
        return dates
    }
    function choose(d) {
        if (page === 0) pages.reveal((d.getFullYear()-year)*12 + d.getMonth()-month)
        selected = d
        page = 0
    }
    function resetToday() {
        choose(today)
        selected = Qt.binding(()=>today)
    }
    function move(delta) {
        selected = Dates.shift(selected,delta)
        pages.reveal(delta)
    }
    property int page: 0
    spacing: Orla.inset
    RowLayout {
        Accessible.role: Accessible.PageTabList
        Accessible.name: Ki.KI18n.i18nd("orla", "Calendar")
        Accessible.description: Ki.KI18n.i18nd("orla", "Ctrl+Tab to switch sections. Tab to reach controls.")
        spacing: Orla.gap
        OrlaSections {
            id: tabs
            current: dashboard.page
            model: [Ki.KI18n.i18nd("orla", "Month"),Ki.KI18n.i18nd("orla", "Holidays"),Ki.KI18n.i18nd("orla", "Year")]
            Button {
                activeFocusOnTab: activeFocus || selected
                id: tab
                OrlaTip { mainText: tab.text }
                ButtonMotion { control: tab; duration: Orla.quick }
                required property int index
                required property string modelData
                readonly property bool selected: dashboard.page===index
                readonly property color ink: selected ? Orla.inverse : Orla.ink
                padding: 0
                property real expansion: selected ? 1 : 0
                Behavior on expansion { NumberAnimation { duration: Orla.duration; easing.type: Easing.OutCubic } }
                Layout.preferredWidth: Orla.tabWidth(dashboard.width, 3, expansion)
                Layout.minimumWidth: 0
                Layout.preferredHeight: Orla.tabSize
                text: modelData
                Accessible.name: text
                Accessible.role: Accessible.PageTab
                Accessible.onPressAction: if (enabled && visible) {
                    if (!Accessible.selected) click()
                    forceActiveFocus(Qt.TabFocusReason)
                }
                Accessible.selectable: true
                Accessible.selected: selected
                onClicked: dashboard.page=index
                background: OrlaSurface {
                    radius: Orla.cornerRadius
                    color: Orla.action(tab.selected, tab.hovered || tab.down)
                    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                    keyboardFocus: tab.visualFocus
                }
                contentItem: Item {
                    Row {
                        anchors.centerIn: parent
                        spacing: 8
                        Glyph { anchors.verticalCenter: parent.verticalCenter; kind: ["month","events","year"][tab.index]; ink: tab.ink }
                        Text { anchors.verticalCenter: parent.verticalCenter; visible: tab.selected && tab.width > implicitWidth + 48; text: tab.text; color: tab.ink; font: Orla.fonts.tab }
                    }
                }
            }
        }
    }
    Pages {
        id: pages
        currentIndex: dashboard.page
        Layout.fillWidth: true
        Layout.fillHeight: true
        MonthPage { calendar: dashboard }
        EventsPage { calendar: dashboard }
        YearPage { calendar: dashboard }
    }
}
