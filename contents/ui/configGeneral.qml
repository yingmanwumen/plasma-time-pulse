import QtQuick
import QtQuick.Controls as QQC2
import QtQuick.Layouts
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM
import org.kde.plasma.clock as PlasmaClock

import "../code/timeCalc.js" as TimeCalc

KCM.SimpleKCM {
    id: configRoot

    property alias cfg_weekStartsMonday: weekStartsMondayCheck.checked
    property alias cfg_showHeader: showHeaderCheck.checked
    property alias cfg_showWorkProgress: showWorkCheck.checked
    property alias cfg_enableHolidayEffects: holidayEffectsCheck.checked
    property alias cfg_decimalPlaces: decimalSpin.value
    property alias cfg_barHeight: barHeightSpin.value
    property alias cfg_cornerRadius: cornerRadiusSpin.value
    property alias cfg_bgOpacity: bgOpacitySpin.value
    property string cfg_detailMode: "remaining"
    property string cfg_colorMode: "colorful"
    property string cfg_language: "auto"
    property int cfg_refreshInterval: 1
    property string cfg_workStart: "09:00"
    property string cfg_workEnd: "18:00"
    property string cfg_timeZone: "Local"

    readonly property var detailValues: ["both", "progress", "remaining", "hidden"]
    readonly property var colorValues: [
        "colorful",
        "system",
        "monochrome",
        "catppuccin",
        "nord",
        "tokyonight",
        "dracula",
        "gruvbox",
        "rosepine"
    ]
    readonly property var languageValues: ["auto", "zh", "en", "ja", "fr"]
    readonly property var refreshValues: [1, 5, 10, 30, 60, 300]
    readonly property var tzValues: ["Local"].concat(TimeCalc.COMMON_TIMEZONES).concat(["__custom__"])

    property bool customTzMode: false

    readonly property string resolvedLang: TimeCalc.resolveLang(cfg_language, Qt.locale().name)
    readonly property var uiText: TimeCalc.getConfigStrings(resolvedLang)

    readonly property int workStartMin: {
        var m = TimeCalc.parseTimeMinutes(cfg_workStart);
        return m >= 0 ? m : 540;
    }
    readonly property int workEndMin: {
        var m = TimeCalc.parseTimeMinutes(cfg_workEnd);
        return m >= 0 ? m : 1080;
    }
    readonly property bool workTimeInvalid: cfg_showWorkProgress && workEndMin <= workStartMin

    readonly property var customUtcOffset: cfg_timeZone === "Local" ? null : TimeCalc.parseUtcOffsetMinutes(cfg_timeZone)

    PlasmaClock.Clock {
        id: tzValidator
        timeZone: (configRoot.cfg_timeZone === "Local" || configRoot.customUtcOffset !== null || configRoot.cfg_timeZone.trim().length === 0)
            ? "Local"
            : configRoot.cfg_timeZone.trim()
        trackSeconds: false
    }

    readonly property bool customTzValid: cfg_timeZone === "Local"
        || customUtcOffset !== null
        || (cfg_timeZone.trim().length > 0 && tzValidator.valid)

    function syncCustomTzMode() {
        var idx = tzValues.indexOf(cfg_timeZone);
        if (idx < 0 && cfg_timeZone !== "Local") {
            customTzMode = true;
        }
    }

    Component.onCompleted: syncCustomTzMode()
    onCfg_timeZoneChanged: syncCustomTzMode()

    Kirigami.FormLayout {
        QQC2.ComboBox {
            id: languageCombo
            Kirigami.FormData.label: configRoot.uiText.languageLabel
            model: [configRoot.uiText.autoOption, "中文", "English", "日本語", "Français"]
            currentIndex: Math.max(0, configRoot.languageValues.indexOf(configRoot.cfg_language))
            onActivated: index => {
                configRoot.cfg_language = configRoot.languageValues[index];
            }
        }

        QQC2.ComboBox {
            id: timeZoneCombo
            Kirigami.FormData.label: configRoot.uiText.timeZoneLabel
            model: [configRoot.uiText.timeZoneSystem].concat(TimeCalc.COMMON_TIMEZONES).concat([configRoot.uiText.timeZoneCustom])
            currentIndex: {
                if (configRoot.customTzMode) return configRoot.tzValues.length - 1;
                var idx = configRoot.tzValues.indexOf(configRoot.cfg_timeZone);
                return idx >= 0 ? idx : configRoot.tzValues.length - 1;
            }
            onActivated: index => {
                var val = configRoot.tzValues[index];
                if (val === "__custom__") {
                    configRoot.customTzMode = true;
                    if (configRoot.cfg_timeZone === "Local") {
                        customTzField.text = "";
                    }
                    customTzField.forceActiveFocus();
                } else {
                    configRoot.customTzMode = false;
                    configRoot.cfg_timeZone = val;
                }
            }
        }

        RowLayout {
            visible: configRoot.customTzMode
            Kirigami.FormData.label: configRoot.uiText.timeZoneCustomLabel
            spacing: Kirigami.Units.smallSpacing

            QQC2.TextField {
                id: customTzField
                placeholderText: configRoot.uiText.timeZonePlaceholder
                text: configRoot.cfg_timeZone === "Local" ? "" : configRoot.cfg_timeZone
                implicitWidth: Kirigami.Units.gridUnit * 14
                onTextEdited: {
                    var trimmed = text.trim();
                    configRoot.cfg_timeZone = trimmed.length > 0 ? trimmed : "Local";
                }
            }

            QQC2.Label {
                visible: customTzField.text.trim().length > 0
                text: {
                    if (!configRoot.customTzValid) return configRoot.uiText.timeZoneInvalid;
                    if (configRoot.customUtcOffset !== null) return customTzField.text.trim().toUpperCase();
                    return tzValidator.timeZoneCode + " (" + tzValidator.timeZoneOffset + ")";
                }
                color: configRoot.customTzValid ? Kirigami.Theme.positiveTextColor : Kirigami.Theme.negativeTextColor
                font.pointSize: Kirigami.Theme.smallFont.pointSize
            }
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.CheckBox {
            id: showWorkCheck
            Kirigami.FormData.label: configRoot.uiText.workLabel
            text: configRoot.uiText.workCheck
        }

        RowLayout {
            visible: showWorkCheck.checked
            Kirigami.FormData.label: configRoot.uiText.workStartLabel
            spacing: Kirigami.Units.smallSpacing

            QQC2.SpinBox {
                id: workStartHourSpin
                from: 0
                to: 23
                value: Math.floor(configRoot.workStartMin / 60)
                textFromValue: function(value) { return TimeCalc.pad2(value); }
                onValueModified: {
                    configRoot.cfg_workStart = TimeCalc.formatMinutesHHMM(value * 60 + workStartMinSpin.value);
                }
            }

            QQC2.Label { text: ":" }

            QQC2.SpinBox {
                id: workStartMinSpin
                from: 0
                to: 59
                value: configRoot.workStartMin % 60
                textFromValue: function(value) { return TimeCalc.pad2(value); }
                onValueModified: {
                    configRoot.cfg_workStart = TimeCalc.formatMinutesHHMM(workStartHourSpin.value * 60 + value);
                }
            }
        }

        RowLayout {
            visible: showWorkCheck.checked
            Kirigami.FormData.label: configRoot.uiText.workEndLabel
            spacing: Kirigami.Units.smallSpacing

            QQC2.SpinBox {
                id: workEndHourSpin
                from: 0
                to: 23
                value: Math.floor(configRoot.workEndMin / 60)
                textFromValue: function(value) { return TimeCalc.pad2(value); }
                onValueModified: {
                    configRoot.cfg_workEnd = TimeCalc.formatMinutesHHMM(value * 60 + workEndMinSpin.value);
                }
            }

            QQC2.Label { text: ":" }

            QQC2.SpinBox {
                id: workEndMinSpin
                from: 0
                to: 59
                value: configRoot.workEndMin % 60
                textFromValue: function(value) { return TimeCalc.pad2(value); }
                onValueModified: {
                    configRoot.cfg_workEnd = TimeCalc.formatMinutesHHMM(workEndHourSpin.value * 60 + value);
                }
            }
        }

        QQC2.Label {
            visible: configRoot.workTimeInvalid
            text: configRoot.uiText.workInvalidHint
            color: Kirigami.Theme.negativeTextColor
            font.pointSize: Kirigami.Theme.smallFont.pointSize
        }

        Kirigami.Separator {
            Kirigami.FormData.isSection: true
        }

        QQC2.ComboBox {
            id: colorCombo
            Kirigami.FormData.label: configRoot.uiText.colorLabel
            model: configRoot.uiText.colorOptions
            currentIndex: Math.max(0, configRoot.colorValues.indexOf(configRoot.cfg_colorMode))
            onActivated: index => {
                configRoot.cfg_colorMode = configRoot.colorValues[index];
            }
        }

        QQC2.ComboBox {
            id: detailCombo
            Kirigami.FormData.label: configRoot.uiText.detailLabel
            model: configRoot.uiText.detailOptions
            currentIndex: Math.max(0, configRoot.detailValues.indexOf(configRoot.cfg_detailMode))
            onActivated: index => {
                configRoot.cfg_detailMode = configRoot.detailValues[index];
            }
        }

        QQC2.CheckBox {
            id: showHeaderCheck
            Kirigami.FormData.label: configRoot.uiText.headerLabel
            text: configRoot.uiText.headerCheck
        }

        QQC2.CheckBox {
            id: weekStartsMondayCheck
            Kirigami.FormData.label: configRoot.uiText.weekStartLabel
            text: configRoot.uiText.weekStartCheck
        }

        QQC2.CheckBox {
            id: holidayEffectsCheck
            Kirigami.FormData.label: configRoot.uiText.holidayLabel
            text: configRoot.uiText.holidayCheck
        }

        QQC2.SpinBox {
            id: decimalSpin
            Kirigami.FormData.label: configRoot.uiText.decimalLabel
            from: 0
            to: 2
        }

        QQC2.ComboBox {
            id: refreshCombo
            Kirigami.FormData.label: configRoot.uiText.refreshLabel
            model: configRoot.uiText.refreshOptions
            currentIndex: Math.max(0, configRoot.refreshValues.indexOf(configRoot.cfg_refreshInterval))
            onActivated: index => {
                configRoot.cfg_refreshInterval = configRoot.refreshValues[index];
            }
        }

        QQC2.SpinBox {
            id: barHeightSpin
            Kirigami.FormData.label: configRoot.uiText.barHeightLabel
            from: 4
            to: 16
        }

        QQC2.SpinBox {
            id: cornerRadiusSpin
            Kirigami.FormData.label: configRoot.uiText.cornerRadiusLabel
            from: 0
            to: 32
        }

        QQC2.SpinBox {
            id: bgOpacitySpin
            Kirigami.FormData.label: configRoot.uiText.bgOpacityLabel
            from: 0
            to: 100
            stepSize: 5
        }
    }
}
