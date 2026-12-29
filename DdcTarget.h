#pragma once
#include <QRegularExpression>
#include <QStringList>

inline QStringList ddcTarget(const QString &listing)
{
    static const QRegularExpression connector(R"(^DRM connector:\s+\S+-DP-2$)");
    static const QRegularExpression monitor(R"(^Monitor:\s+HKM:MCR-VLK24BL01:([A-Za-z0-9._-]+)$)");
    QString serial;
    QStringList detected;
    bool selected = false;
    for (const auto &raw : listing.split('\n')) {
        const auto line = raw.trimmed();
        if (line.isEmpty() || line.startsWith("Display ") || line.startsWith("DRM connector:"))
            selected = connector.match(line).hasMatch();
        if (!line.startsWith("Monitor:")) continue;
        const auto match = monitor.match(line);
        if (match.hasMatch()) {
            detected.append(match.captured(1));
            if (selected) {
                if (!serial.isEmpty()) return {};
                serial = detected.last();
            }
        }
        selected = false;
    }
    if (serial.isEmpty() || detected.count(serial) != 1) return {};
    return {"--mfg", "HKM", "--model", "MCR-VLK24BL01", "--sn", serial};
}
