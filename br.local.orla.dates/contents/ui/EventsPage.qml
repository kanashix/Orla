pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Layouts
import QtQuick.Controls
import "Dates.js" as Dates

ListView {
    id: events
    Accessible.role: Accessible.List
    Accessible.name: Ki.KI18n.i18nd("orla", "Upcoming holidays and observances")
    required property var calendar
    clip: true; spacing: Orla.gap
    // Keep the bounded year of events in the accessibility tree while scrolling.
    displayMarginBeginning: Math.max(0, contentHeight)
    displayMarginEnd: displayMarginBeginning
    model: calendar.upcoming
    OrlaNotice {
        anchors.centerIn: parent; visible: events.count === 0
        kind: OrlaNotice.Empty; width: events.width; fonts: Orla.fonts; title: Ki.KI18n.i18nd("orla", "No upcoming events")
    }
    boundsBehavior: Flickable.StopAtBounds
    ScrollBar.vertical: OrlaScrollBar { id: scrollBar }
    delegate: AbstractButton {
        id: row
        required property int index
        onVisualFocusChanged: if (visualFocus) events.positionViewAtIndex(index, ListView.Contain)
        OrlaTip { mainText: row.Accessible.name }
        ButtonMotion { control: row; duration: Orla.quick }
        required property var modelData
        readonly property int days: modelData.serial-Dates.serial(events.calendar.today)
        readonly property string countdown: days===0?Ki.KI18n.i18nd("orla", "Today"):days===1?Ki.KI18n.i18nd("orla", "Tomorrow"):Ki.KI18n.i18nd("orla", "In %1 days", days)
        readonly property string fullDate: Dates.cap(modelData.when.toLocaleDateString(events.calendar.locale,Locale.LongFormat))
        width: events.width - scrollBar.gutter
        height: eventRow.implicitHeight
        Accessible.selectable: true
        Accessible.selected: eventRow.chosen
        Accessible.description: eventRow.chosen ? Ki.KI18n.i18nd("orla", "Selected date") : ""
        Accessible.name: modelData.name+" · "+fullDate+" · "+countdown+(modelData.extra?Ki.KI18n.i18nd("orla", " · Observance"):Ki.KI18n.i18nd("orla", " · Holiday"))
        onClicked: events.calendar.choose(modelData.when)
        background: OrlaListRow {
            id: eventRow
            viewport: events
            chosen: row.modelData.serial === Dates.serial(events.calendar.selected)
            highlighted: row.hovered || row.down
            keyboardFocus: row.visualFocus
        }
        contentItem: Item {
            RowLayout {
                anchors.fill: parent; anchors.leftMargin: Orla.gap; anchors.rightMargin: Orla.inset; spacing: Orla.gap
                Rectangle {
                    Layout.preferredWidth: 40; Layout.preferredHeight: 40; radius: Orla.cornerRadius
                    color: row.modelData.extra?"transparent":eventRow.foreground; border.color:eventRow.foreground; border.width:2
                    Text { anchors.centerIn: parent; text: row.modelData.when.getDate(); font: Orla.fonts.tab; color:row.modelData.extra ? eventRow.foreground : eventRow.chosen ? Orla.ink : Orla.inverse }
                }
                ColumnLayout {
                    spacing: Orla.lineGap; Layout.fillWidth: true
                    Text { Layout.fillWidth: true; text: row.modelData.name; color:eventRow.foreground;font: Orla.fonts.label; fontSizeMode:Text.HorizontalFit;minimumPixelSize:11;elide:Text.ElideRight }
                    Text { Layout.fillWidth: true; text: row.fullDate+(row.modelData.extra?Ki.KI18n.i18nd("orla", " · Special date"):""); color:eventRow.secondary; font: Orla.fonts.caption; fontSizeMode:Text.HorizontalFit;minimumPixelSize:10;elide:Text.ElideRight }
                }
                Text { text: row.countdown; font: Orla.fonts.caption; color:row.days === 0 ? eventRow.foreground : eventRow.secondary }
            }
        }
    }
}
