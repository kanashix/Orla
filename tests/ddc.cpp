#include "../DdcTarget.h"

int main()
{
    const QString primary = "DRM connector: card0-DP-1\nMonitor: HKM:MCR-VLK24BL01:A";
    const QString secondary = "DRM connector: card0-DP-2\n   Monitor: HKM:MCR-VLK24BL01:B";
    const QStringList expected{"--mfg", "HKM", "--model", "MCR-VLK24BL01", "--sn", "B"};
    if (ddcTarget(primary + "\n\n" + secondary) != expected) return 1;
    if (!ddcTarget(primary).isEmpty()) return 2;
    if (!ddcTarget(primary + "\n\n" + secondary.chopped(1) + "A").isEmpty()) return 3;
    if (!ddcTarget(secondary + "\n\n" + secondary + "2").isEmpty()) return 4;
    if (!ddcTarget(secondary.chopped(1)).isEmpty()) return 5;
    if (!ddcTarget("DRM connector: card0-DP-2\n" + primary).isEmpty()) return 6;
    return 0;
}
