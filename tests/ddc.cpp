#include "../DdcTarget.h"

int main()
{
    const QString first = "DRM connector: card0-HDMI-A-1\nMonitor: DEL:Wide Screen:A";
    const QString second = "DRM connector: card1-DP-3\n   Monitor: HKM:Monitor:B";
    const QStringList expected{"--mfg", "HKM", "--model", "Monitor", "--sn", "B"};
    const auto devices = ddcTargets(first + "\n\n" + second);
    if (devices.size() != 2 || devices.value("DP-3") != expected) return 1;
    if (devices.value("HDMI-A-1").value(3) != "Wide Screen") return 2;
    if (!ddcTargets(first + "\n\n" + second.chopped(1) + "A").isEmpty()) return 3;
    if (!ddcTargets(second + "\n\n" + second + "2").isEmpty()) return 4;
    if (!ddcTargets(second.chopped(1)).isEmpty()) return 5;
    if (ddcTargets("DRM connector: card0-DP-2\n" + first).contains("DP-2")) return 6;
    QList<OutputInfo> screens{{"eDP-1", "Laptop"}, {"HDMI-A-1", "Wide Screen"}, {"DP-3", "Monitor"}};
    if (powerPort(screens, "Internal", true) != "eDP-1") return 7;
    if (powerPort(screens, "Vendor Wide Screen", false) != "HDMI-A-1") return 8;
    if (!powerPort(screens, "Unknown", false).isEmpty()) return 9;
    screens.append(OutputInfo{"DP-4", "Monitor"});
    if (!powerPort(screens, "Vendor Monitor", false).isEmpty()) return 10;
    if (powerPort(screens, "DP-4", false) != "DP-4") return 11;
    return 0;
}
