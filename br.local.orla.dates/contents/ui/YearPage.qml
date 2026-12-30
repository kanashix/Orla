pragma ComponentBehavior: Bound
import QtQuick
import org.kde.ki18n as Ki
import "style"
import QtQuick.Controls
import QtQuick.Layouts
import "Dates.js" as Dates

ColumnLayout {
    id: yearPage
    required property var calendar
    spacing: Orla.inset
    RowLayout {
        spacing: Orla.gap
        Text {
            Layout.fillWidth: true; text: yearPage.calendar.year; color: Orla.ink
            font: Orla.fonts.title
        }
        Nav { calendar: yearPage.calendar; annual: true }
    }
    GridLayout {
        columns: 3; columnSpacing: 8; rowSpacing: 8
        Layout.fillHeight: true
        Repeater {
            id: cells
            property Item cursor: null
            model: 12
            AbstractButton {
                id: card
                OrlaTip { mainText: card.Accessible.name }
                ButtonMotion { control: card; duration: Orla.quick }
                required property int index
                readonly property bool chosen: yearPage.calendar.month === index
                activeFocusOnTab: activeFocus || (!cells.cursor && chosen)
                onActiveFocusChanged: {
                    if (activeFocus) cells.cursor = this
                    else if (cells.cursor === this) cells.cursor = null
                }
                Keys.onPressed: event => {
                    if (event.modifiers !== Qt.NoModifier) return
                    const delta = event.key === Qt.Key_Left ? -1 : event.key === Qt.Key_Right ? 1
                                : event.key === Qt.Key_Up ? -3 : event.key === Qt.Key_Down ? 3 : 0
                    if (!delta) return
                    event.accepted = true
                    cells.itemAt(index + delta)?.forceActiveFocus(Qt.TabFocusReason)
                }
                Accessible.selectable: true
                Accessible.selected: chosen
                Accessible.description: chosen ? Ki.KI18n.i18nd("orla", "Selected month") : ""
                readonly property bool current: yearPage.calendar.today.getFullYear()===yearPage.calendar.year && yearPage.calendar.today.getMonth()===index
                readonly property string title: Dates.cap(Dates.date(yearPage.calendar.year,index,1).toLocaleDateString(yearPage.calendar.locale,"MMMM"))
                Accessible.name: title+" "+yearPage.calendar.year + (current ? Ki.KI18n.i18nd("orla", ", current month") : "")
                Layout.fillWidth: true; Layout.fillHeight: true
                Layout.preferredWidth: 1; Layout.preferredHeight: 1
                onClicked: yearPage.calendar.choose(Dates.shift(yearPage.calendar.selected,index-yearPage.calendar.month))
                background: OrlaSurface {
                    radius: Orla.cornerRadius
                    color: Orla.action(card.chosen, card.hovered || card.down)
                    outline: card.current && !card.chosen ? Orla.ink : Orla.line
                    Behavior on color { ColorAnimation { duration: Orla.quick; easing.type: Easing.OutCubic } }
                    keyboardFocus: card.visualFocus
                }
                contentItem: Item {
                    Text {
                        id: heading
                        anchors.top: parent.top; anchors.topMargin: Orla.gap; anchors.left: parent.left; anchors.leftMargin: 16
                        anchors.right: parent.right; anchors.rightMargin: Orla.inset; fontSizeMode: Text.HorizontalFit; minimumPixelSize: 10; text: card.title; font: Orla.fonts.label; color: card.chosen ? Orla.inverse : Orla.ink
                    }
                    Canvas {
                        anchors.top: heading.bottom; anchors.topMargin: Orla.lineGap; anchors.bottom: parent.bottom; anchors.bottomMargin: 8
                        anchors.left: parent.left; anchors.right: parent.right; anchors.leftMargin: 16; anchors.rightMargin: 16
                        property color dotColor: heading.color
                        onDotColorChanged: requestPaint()
                        property int year: yearPage.calendar.year
                        property date today: yearPage.calendar.today
                        onYearChanged: requestPaint()
                        onTodayChanged: requestPaint()
                        onVisibleChanged: if(visible) requestPaint()
                        onPaint: {
                            if (width <= 0 || height <= 0) return
                            const c=getContext("2d")
                            c.reset()
                            const start=Dates.offset(year,card.index,yearPage.calendar.locale.firstDayOfWeek)
                            const count=Dates.date(year,card.index+1,0).getDate()
                            const r=Math.min(2.1,height/20)
                            for(let d=1;d<=count;d++) {
                                const n=start+d-1, now=card.current && d===today.getDate()
                                c.beginPath()
                                c.arc((n%7+.5)*width/7,(Math.floor(n/7)+.5)*height/6,now?r*1.8:r,0,Math.PI*2)
                                c.fillStyle=now?dotColor:Qt.alpha(dotColor,0.55)
                                c.fill()
                            }
                        }
                    }
                }
            }
        }
    }
}
