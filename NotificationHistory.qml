pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls.Basic
import org.kde.ki18n as Ki
import org.kde.kirigami as Kirigami
import org.kde.notificationmanager as NM

ListView {
    id: history
    objectName: "notificationHistory"
    required property SurfacePalette tones
    required property Typography fonts
    required property int duration
    clip: true
    spacing: 8
    boundsBehavior: Flickable.StopAtBounds
    activeFocusOnTab: count > 0
    Accessible.role: Accessible.List
    Accessible.name: Ki.KI18n.i18nd("orla", "Notifications")
    ScrollBar.vertical: OrlaScrollBar { id: bar; ink: history.tones.ink; duration: history.duration }
    NM.Settings { id: settings }
    model: visible ? feed : null
    NM.Notifications {
        id: feed
        showNotifications: true
        showJobs: false
        showExpired: true
        showDismissed: true
        showAddedDuringInhibition: true
        blacklistedDesktopEntries: settings.historyBlacklistedApplications
        blacklistedNotifyRcNames: settings.historyBlacklistedServices
        urgencies: NM.Notifications.NormalUrgency | NM.Notifications.CriticalUrgency
            | (settings.lowPriorityHistory ? NM.Notifications.LowUrgency : 0)
        groupMode: NM.Notifications.GroupDisabled
        sortOrder: Qt.DescendingOrder
    }

    // Render text only. Never load images or links embedded in notification bodies.
    function plain(body) {
        return (body || "").replace(/<br\s*\/?\s*>|<\/p>/gi, "\n").replace(/<[^>]*>/g, "")
            .replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&quot;/g, '"')
            .replace(/&apos;/g, "'").replace(/&nbsp;/g, " ")
            .replace(/&#(x[\da-f]+|\d+);/gi, (match, code) => {
                const point = Number(code[0].toLowerCase() === "x" ? "0" + code : code)
                return point > 0 && point <= 0x10ffff ? String.fromCodePoint(point) : match
            }).replace(/&amp;/g, "&").trim()
    }
    function timestamp(date) {
        if (!date || isNaN(date.getTime())) return ""
        return date.toDateString() === new Date().toDateString()
            ? date.toLocaleTimeString(Qt.locale(), Locale.ShortFormat)
            : date.toLocaleString(Qt.locale(), Locale.ShortFormat)
    }
    Keys.onPressed: event => {
        if (event.modifiers !== Qt.NoModifier) return
        switch (event.key) {
        case Qt.Key_Home: currentIndex = 0; positionViewAtBeginning(); break
        case Qt.Key_End: currentIndex = count - 1; positionViewAtEnd(); break
        case Qt.Key_PageDown: contentY = Math.min(originY + Math.max(0, contentHeight - height), contentY + height - 16); break
        case Qt.Key_PageUp: contentY = Math.max(originY, contentY - height + 16); break
        default: return
        }
        event.accepted = true
    }
    onCountChanged: if (atYBeginning && !activeFocus) Qt.callLater(positionViewAtBeginning)

    delegate: OrlaSurface {
        id: entry
        required property var model
        width: history.width - bar.gutter
        height: content.implicitHeight + 16
        radius: 16
        tones: history.tones
        color: tones.tile
        keyboardFocus: ListView.isCurrentItem && history.activeFocus
        readonly property string app: model.applicationName || model.desktopEntry || "Plasma"
        readonly property string title: model.summary || ""
        readonly property string message: history.plain(model.body)
        readonly property string time: history.timestamp(model.updated) || history.timestamp(model.created)
        Accessible.role: Accessible.ListItem
        Accessible.name: [app, time, title, message === title ? "" : message].filter(Boolean).join(". ")
        Accessible.selected: ListView.isCurrentItem
        Kirigami.Icon {
            id: appIcon
            x: 16; y: 8; width: 24; height: 24
            color: entry.tones.ink
            readonly property string iconName: entry.model.applicationIconName || entry.model.iconName || ""
            source: /^[\w.-]+$/.test(iconName) ? iconName : ""
            visible: valid && entry.model.desktopEntry !== "org.kde.plasmashell"
            Accessible.ignored: true
        }
        Glyph {
            anchors.centerIn: appIcon
            visible: !appIcon.visible
            kind: "notifications"
            ink: entry.tones.ink
            Accessible.ignored: true
        }
        Column {
            id: content
            x: 48; anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 64
            spacing: 4
            Row {
                width: parent.width; spacing: 8
                Text {
                    width: parent.width - stamp.width - 8
                    text: entry.app; elide: Text.ElideRight
                    textFormat: Text.PlainText; font: history.fonts.caption; color: entry.tones.secondary
                    Accessible.ignored: true
                }
                Text {
                    id: stamp
                    text: entry.time; font: history.fonts.caption; color: entry.tones.secondary
                    Accessible.ignored: true
                }
            }
            Text {
                width: parent.width; visible: !!text
                text: entry.title; textFormat: Text.PlainText; wrapMode: Text.Wrap
                font: history.fonts.label; color: entry.tones.ink
                Accessible.ignored: true
            }
            Text {
                width: parent.width; visible: !!text && text !== entry.title
                text: entry.message; textFormat: Text.PlainText; wrapMode: Text.Wrap
                font: history.fonts.body; color: entry.tones.ink
                Accessible.ignored: true
            }
        }
    }
    OrlaNotice {
        anchors.centerIn: parent; width: parent.width
        visible: history.count === 0
        tones: history.tones; fonts: history.fonts
        kind: OrlaNotice.Empty
        title: Ki.KI18n.i18nd("orla", "No notifications")
    }
}
