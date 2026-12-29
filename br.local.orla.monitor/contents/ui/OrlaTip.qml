import QtQuick
import org.kde.kirigami as Kirigami
import org.kde.plasma.core as Core

Core.ToolTipArea {
    id: tip
    anchors.fill: parent
    active: mainText.length > 0
    textFormat: Text.PlainText
    hideOnClick: true
    interactive: false

    mainItem: Column {
        id: contents
        spacing: 4
        padding: 4
        // Let the dialog follow the content, even when a track changes after startup.
        readonly property int textWidth: Math.min(320, Math.ceil(Math.max(title.implicitWidth, detail.implicitWidth)) + 1)
        Kirigami.Theme.inherit: false
        Kirigami.Theme.colorSet: Kirigami.Theme.Tooltip
        Text {
            id: title
            width: contents.textWidth
            text: tip.mainText
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font.family: Kirigami.Theme.defaultFont.family
            font.pointSize: Kirigami.Theme.defaultFont.pointSize
            font.weight: Font.DemiBold
            color: Kirigami.Theme.textColor
        }
        Text {
            id: detail
            width: contents.textWidth
            visible: text.length > 0
            text: tip.subText
            textFormat: Text.PlainText
            wrapMode: Text.Wrap
            font: Kirigami.Theme.smallFont
            color: Kirigami.Theme.textColor
        }
    }
}
