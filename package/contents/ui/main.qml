// SPDX-FileCopyrightText: 2026 ARVV-source
// SPDX-License-Identifier: GPL-3.0-or-later
// Battery. Almost everything comes from system signals; only the watts are polled, every 10 s.
import QtQuick
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.ksysguard.sensors as Sensors
import org.kde.plasma.components as PC
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.plasmoid
import org.kde.plasma.private.battery as Battery

PlasmoidItem {
    id: root

    readonly property string wattsSensor: "lmsensors/BAT0-acpi-0/power1"
    readonly property bool charging: battery.state === Battery.BatteryControlModel.Charging
    readonly property bool discharging: battery.state === Battery.BatteryControlModel.Discharging
    property int health: 0

    readonly property string status: {
        if (!battery.hasInternalBatteries) return i18n("No battery");
        if (charging) return timeLeft ? i18n("Charging, full in %1", timeLeft) : i18n("Charging");
        if (discharging) return timeLeft ? i18n("%1 left", timeLeft) : i18n("On battery");
        if (battery.state === Battery.BatteryControlModel.FullyCharged) return i18n("Full");
        return i18n("Plugged in, paused"); // reached the charge limit
    }
    readonly property string timeLeft: {
        const m = Math.round(battery.smoothedRemainingMsec / 60000);
        if (m <= 0) return "";
        return m < 60 ? i18n("%1 min", m) : i18n("%1 h %2 min", Math.floor(m / 60), m % 60);
    }

    Plasmoid.backgroundHints: PlasmaCore.Types.StandardBackground
    preferredRepresentation: fullRepresentation

    Battery.BatteryControlModel { id: battery }
    Instantiator { // health of the internal battery
        model: battery
        delegate: QtObject {
            required property var model
            readonly property int s: model.IsPowerSupply ? model.Capacity : 0
            onSChanged: if (s > 0) root.health = s
            Component.onCompleted: if (s > 0) root.health = s
        }
    }
    Sensors.Sensor { id: watts; sensorId: root.wattsSensor; updateRateLimit: 10000 }

    fullRepresentation: Item {
        Layout.minimumWidth: Kirigami.Units.gridUnit * 14
        Layout.minimumHeight: Kirigami.Units.gridUnit * 3.5
        Layout.preferredWidth: Kirigami.Units.gridUnit * 22
        Layout.preferredHeight: Kirigami.Units.gridUnit * 5

        ColumnLayout {
            anchors.fill: parent
            spacing: Kirigami.Units.smallSpacing

            RowLayout {
                spacing: Kirigami.Units.largeSpacing
                PC.Label {
                    text: battery.percent + "%"
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.5
                    font.weight: Font.DemiBold
                }
                PC.Label {
                    Layout.fillWidth: true
                    text: root.status
                    elide: Text.ElideRight
                    opacity: 0.8
                }
            }
            Rectangle {
                Layout.fillWidth: true
                implicitHeight: 5
                radius: 2.5
                color: Qt.alpha(Kirigami.Theme.textColor, 0.12)
                Rectangle {
                    height: parent.height
                    radius: parent.radius
                    width: parent.width * Math.max(0, Math.min(100, battery.percent)) / 100
                    color: root.discharging && battery.percent <= 10 ? Kirigami.Theme.negativeTextColor
                         : root.discharging && battery.percent <= 25 ? Kirigami.Theme.neutralTextColor : Kirigami.Theme.highlightColor
                }
            }
            RowLayout {
                component SmallLabel: PC.Label { font: Kirigami.Theme.smallFont; opacity: 0.75 }
                SmallLabel {
                    Layout.fillWidth: true
                    readonly property real w: Number(watts.value) || 0
                    text: w >= 0.1 ? (root.charging ? i18n("Charging at %1 W", w.toFixed(1)) : i18n("Using %1 W", w.toFixed(1))) : ""
                }
                SmallLabel { text: root.health > 0 ? i18n("Health %1%", root.health) : "" }
            }
        }
    }
}
