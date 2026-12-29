#pragma once
#include <QHash>
#include <QRegularExpression>
#include <QStringList>

struct OutputInfo {
    QString port, model;
    bool internal() const {
        static const QRegularExpression builtin("^(eDP|LVDS|DSI)(-|$)", QRegularExpression::CaseInsensitiveOption);
        return builtin.match(port).hasMatch();
    }
};

inline QString powerPort(const QList<OutputInfo> &screens, const QString &label, bool internal)
{
    QStringList matches;
    for (const auto &s : screens) {
        if (internal ? s.internal() :
            (!s.internal() && (label == s.port || (!s.model.isEmpty() &&
              (label.compare(s.model, Qt::CaseInsensitive) == 0 ||
               label.endsWith(" " + s.model, Qt::CaseInsensitive))))))
            matches << s.port;
    }
    return matches.size() == 1 ? matches.first() : QString{};
}

inline QHash<QString, QStringList> ddcTargets(const QString &listing)
{
    static const QRegularExpression connector(R"(^DRM connector:\s+card\d+-(\S+)$)");
    static const QRegularExpression monitor(R"(^Monitor:\s+([A-Za-z]{3}):([^:]+):([A-Za-z0-9._-]+)$)");
    QHash<QString, QStringList> targets;
    QStringList seen, ports;
    QString port;
    for (const auto &raw : listing.split('\n')) {
        const auto line = raw.trimmed();
        if (line.isEmpty() || line.startsWith("Display ") || line.startsWith("Invalid display"))
            port.clear();
        if (line.startsWith("DRM connector:")) {
            port = connector.match(line).captured(1);
            ports << port;
        }
        if (!line.startsWith("Monitor:")) continue;
        const auto match = monitor.match(line);
        if (match.hasMatch()) {
            const auto serial = match.captured(3);
            seen << serial;
            if (!port.isEmpty() && !serial.startsWith('-') && !match.captured(2).startsWith('-'))
                targets[port] = {"--mfg", match.captured(1), "--model", match.captured(2), "--sn", serial};
        }
        port.clear();
    }
    targets.removeIf([&](auto it) {
        return ports.count(it.key()) != 1 || seen.count(it.value().last()) != 1;
    });
    return targets;
}
