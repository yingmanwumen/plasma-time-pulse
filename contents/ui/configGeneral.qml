import QtQuick
import QtQuick.Controls as QQC2
import org.kde.kirigami as Kirigami
import org.kde.kcmutils as KCM

import "../code/timeCalc.js" as TimeCalc

KCM.SimpleKCM {
    id: configRoot

    property alias cfg_weekStartsMonday: weekStartsMondayCheck.checked
    property alias cfg_showHeader: showHeaderCheck.checked
    property alias cfg_decimalPlaces: decimalSpin.value
    property alias cfg_barHeight: barHeightSpin.value
    property alias cfg_cornerRadius: cornerRadiusSpin.value
    property alias cfg_bgOpacity: bgOpacitySpin.value
    property string cfg_detailMode: "remaining"
    property string cfg_colorMode: "colorful"
    property string cfg_language: "auto"
    property int cfg_refreshInterval: 1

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

    readonly property string resolvedLang: TimeCalc.resolveLang(cfg_language, Qt.locale().name)
    readonly property var uiText: TimeCalc.getConfigStrings(resolvedLang)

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
