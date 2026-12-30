pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Controls
import QtQuick.Layouts
import "Dates.js" as Dates

ColumnLayout {
    id: page
    required property var calendar
    spacing: Orla.inset
    RowLayout {
        spacing: Orla.inset
        AbstractButton {
            id: todayButton
            OrlaTip { mainText: todayButton.Accessible.name }
            ButtonMotion { control: todayButton; duration: Orla.quick }
            Layout.preferredWidth: 64; Layout.preferredHeight: 64
            Accessible.name: Ki.KI18n.i18nd("orla", "Go to today")
            onClicked: calendar.resetToday()
            background: Badge { keyboardFocus: todayButton.visualFocus; fill: todayButton.hovered || todayButton.down ? Orla.hover : Orla.tile; Behavior on fill { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } } }
            contentItem: Text {
                text: calendar.selected.getDate(); font: Orla.fonts.value
                verticalAlignment: Text.AlignVCenter; horizontalAlignment: Text.AlignHCenter; color: Orla.ink
            }
        }
        ColumnLayout {
            Layout.fillWidth: true
            spacing: Orla.lineGap
            Text {
                Layout.fillWidth: true
                text: Dates.cap(calendar.selected.toLocaleDateString(calendar.locale,"MMMM"))+(calendar.year!==calendar.today.getFullYear()?" "+calendar.year:"")
                font: Orla.fonts.title; color: Orla.ink
                fontSizeMode: Text.HorizontalFit; minimumPixelSize: 15
            }
            Text {
                Layout.fillWidth: true
                text: Ki.KI18n.i18nd("orla", "%1 · week %2", Dates.cap(calendar.selected.toLocaleDateString(calendar.locale,"dddd")), Dates.week(calendar.selected))
                font: Orla.fonts.caption; color: Orla.secondary; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 11
            }
        }
        Nav { calendar: page.calendar }
    }
    GridLayout {
        columns: 7; rowSpacing: 0; columnSpacing: 4
        Layout.fillHeight: true
        Repeater {
            model: Array.from({length:7}, (_, i) => Dates.cap(calendar.locale.dayName((calendar.locale.firstDayOfWeek + i) % 7, Locale.ShortFormat)))
            Text {
                required property string modelData
                Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.preferredHeight: 28
                horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter
                text: modelData; font: Orla.fonts.panel; color: Orla.secondary
            }
        }
        Repeater {
            id: cells
            property Item cursor: null
            model: 42
            AbstractButton {
                id: cell
                OrlaTip {
                    mainText: cell.fullDate
                    subText: cell.eventName
                }
                ButtonMotion { control: cell; duration: Orla.quick }
                required property int index
                readonly property date day: Dates.date(calendar.year,calendar.month,1+index-Dates.offset(calendar.year,calendar.month,calendar.locale.firstDayOfWeek))
                readonly property bool chosen: Dates.serial(day)===Dates.serial(calendar.selected)
                readonly property bool current: Dates.serial(day)===Dates.serial(calendar.today)
                readonly property string eventName: calendar.holidays.filter(e=>e.serial===Dates.serial(day)).map(e=>e.name).join(" · ")
                Layout.fillHeight: true; Layout.fillWidth: true
                Layout.preferredHeight: 1; Layout.preferredWidth: 1
                readonly property string fullDate: day.toLocaleDateString(calendar.locale, Locale.LongFormat)
                Accessible.name: [fullDate, current ? Ki.KI18n.i18nd("orla", "Today") : "", eventName].filter(Boolean).join(", ")
                Accessible.selectable: true
                activeFocusOnTab: activeFocus || (!cells.cursor && chosen)
                onActiveFocusChanged: {
                    if (activeFocus) cells.cursor = this
                    else if (cells.cursor === this) cells.cursor = null
                }
                Keys.onPressed: event => {
                    if (event.modifiers !== Qt.NoModifier) return
                    const delta = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1
                                : event.key === Qt.Key_Up ? -7 : event.key === Qt.Key_Down ? 7 : 0
                    if (!delta) return
                    event.accepted = true
                    cells.itemAt(index + delta)?.forceActiveFocus(Qt.TabFocusReason)
                }
                Accessible.selected: chosen
                Accessible.description: chosen ? Ki.KI18n.i18nd("orla", "Selected date") : ""
                onClicked: calendar.choose(day)
                background: Item {
                    OrlaSurface {
                        anchors.centerIn: parent
                        height: Math.min(parent.width,parent.height)-4; width: height
                        radius: Orla.cornerRadius
                        color: cell.chosen || cell.hovered || cell.down ? Orla.action(cell.chosen, cell.hovered || cell.down) : "transparent"
                        keyboardFocus: cell.visualFocus
                        outlined: cell.current || color.a > 0
                        outline: cell.current && !cell.chosen ? Orla.ink : Orla.line
                        Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                    }
                }
                contentItem: Item {
                    Text {
                        anchors.centerIn: parent
                        text: cell.day.getDate(); font: cell.chosen ? Orla.fonts.tab : Orla.fonts.body
                        color: cell.chosen ? Orla.inverse : cell.day.getMonth()===calendar.month ? Orla.ink : Qt.alpha(Orla.ink,0.55)
                    }
                    Rectangle {
                        anchors.bottom: parent.bottom; anchors.bottomMargin: 4
                        anchors.horizontalCenter: parent.horizontalCenter
                        width: 4;height:4;radius:2;visible: !!cell.eventName
                        color: cell.chosen?Orla.inverse:Orla.ink
                    }
                }
            }
        }
    }
}
