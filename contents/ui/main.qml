pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import org.kde.plasma.plasmoid
import org.kde.plasma.core as PlasmaCore
import org.kde.plasma.components as PlasmaComponents3
import org.kde.plasma.clock as PlasmaClock
import org.kde.kirigami as Kirigami

import "../code/timeCalc.js" as TimeCalc

PlasmoidItem {
    id: root

    readonly property bool isHorizontalPanel: Plasmoid.formFactor === PlasmaCore.Types.Horizontal
    readonly property bool isVerticalPanel: Plasmoid.formFactor === PlasmaCore.Types.Vertical
    readonly property bool inPanel: isHorizontalPanel || isVerticalPanel

    preferredRepresentation: inPanel ? compactRepresentation : fullRepresentation
    Plasmoid.backgroundHints: PlasmaCore.Types.NoBackground

    readonly property bool weekStartsMonday: Plasmoid.configuration.weekStartsMonday
    readonly property bool showHeader: Plasmoid.configuration.showHeader
    readonly property string detailMode: Plasmoid.configuration.detailMode
    readonly property string colorMode: Plasmoid.configuration.colorMode
    readonly property int decimalPlaces: Math.max(0, Math.min(2, Plasmoid.configuration.decimalPlaces))
    readonly property string resolvedLang: TimeCalc.resolveLang(Plasmoid.configuration.language, Qt.locale().name)
    readonly property int barHeight: Math.max(4, Math.min(16, Plasmoid.configuration.barHeight))
    readonly property int cornerRadius: Math.max(0, Math.min(32, Plasmoid.configuration.cornerRadius))
    readonly property real bgOpacity: Math.max(0, Math.min(100, Plasmoid.configuration.bgOpacity)) / 100.0
    readonly property int refreshIntervalMs: Math.max(1, Plasmoid.configuration.refreshInterval) * 1000
    readonly property bool showWorkProgress: Plasmoid.configuration.showWorkProgress
    readonly property string workStart: Plasmoid.configuration.workStart
    readonly property string workEnd: Plasmoid.configuration.workEnd
    readonly property string timeZoneSetting: Plasmoid.configuration.timeZone || "Local"
    readonly property bool enableHolidayEffects: Plasmoid.configuration.enableHolidayEffects

    readonly property var directUtcOffset: timeZoneSetting === "Local" ? null : TimeCalc.parseUtcOffsetMinutes(timeZoneSetting)

    PlasmaClock.Clock {
        id: tzClock
        timeZone: (root.timeZoneSetting === "Local" || root.directUtcOffset !== null) ? "Local" : root.timeZoneSetting
        trackSeconds: false
    }

    readonly property var tzOffsetMinutes: {
        if (timeZoneSetting === "Local") return null;
        if (directUtcOffset !== null) return directUtcOffset;
        if (tzClock.valid) return TimeCalc.parseUtcOffsetMinutes(tzClock.timeZoneOffset);
        return null;
    }

    readonly property string tzHeaderTag: {
        if (timeZoneSetting === "Local") return "";
        if (directUtcOffset !== null) return timeZoneSetting.trim().toUpperCase();
        if (tzClock.valid) return tzClock.timeZoneCode || tzClock.timeZoneOffset;
        return "";
    }

    onRefreshIntervalMsChanged: {
        root.now = new Date();
        updateTimer.restart();
    }

    readonly property var activeTheme: TimeCalc.getTheme(colorMode)
    readonly property color themeBg: activeTheme.bg ? activeTheme.bg : Kirigami.Theme.backgroundColor
    readonly property color themeText: activeTheme.text ? activeTheme.text : Kirigami.Theme.textColor
    readonly property color themeBorder: activeTheme.border ? activeTheme.border : Qt.alpha(themeText, 0.14)
    readonly property color themeTrack: activeTheme.track ? activeTheme.track : Qt.alpha(themeText, 0.13)

    function barStartColor(index) {
        if (activeTheme.bars) return activeTheme.bars[index % activeTheme.bars.length][0];
        if (activeTheme.monochrome) return Qt.alpha(themeText, 0.65);
        return Qt.lighter(Kirigami.Theme.highlightColor, 1.15);
    }

    function barEndColor(index) {
        if (activeTheme.bars) return activeTheme.bars[index % activeTheme.bars.length][1];
        if (activeTheme.monochrome) return Qt.alpha(themeText, 0.92);
        return Kirigami.Theme.highlightColor;
    }

    property date now: new Date()
    readonly property var workConfig: ({ enabled: showWorkProgress, start: workStart, end: workEnd })
    readonly property string activeHoliday: TimeCalc.getActiveHoliday(now, tzOffsetMinutes, enableHolidayEffects)
    readonly property var holidayBorderHex: TimeCalc.getHolidayBorderColor(activeHoliday)
    readonly property var nyeCountdown: activeHoliday === "newyear_eve" ? TimeCalc.getNewYearCountdown(now, tzOffsetMinutes, resolvedLang) : null
    readonly property int effectiveRefreshMs: activeHoliday === "newyear_eve" ? 1000 : refreshIntervalMs
    readonly property var headerInfo: showHeader ? TimeCalc.formatHeader(now, resolvedLang, tzOffsetMinutes, tzHeaderTag) : null
    readonly property var periodsData: TimeCalc.computePeriods(now, weekStartsMonday, resolvedLang, tzOffsetMinutes, workConfig)

    onVisibleChanged: {
        if (visible) {
            root.now = new Date();
        }
    }

    function formatDetail(item) {
        if (detailMode === "hidden") return "";
        if (detailMode === "progress") return item.progressText;
        if (detailMode === "remaining") return item.remainingText;
        return item.progressText + "  ·  " + item.remainingText;
    }

    Timer {
        id: updateTimer
        interval: root.effectiveRefreshMs
        running: root.visible
        repeat: true
        triggeredOnStart: true
        onTriggered: root.now = new Date()
    }

    compactRepresentation: MouseArea {
        id: compactRoot

        readonly property var todayData: root.periodsData.length > 4 ? root.periodsData[1] : root.periodsData[0]
        Layout.minimumWidth: compactLayout.implicitWidth + Kirigami.Units.smallSpacing * 2
        Layout.preferredWidth: Layout.minimumWidth
        Layout.minimumHeight: Kirigami.Units.gridUnit
        hoverEnabled: true

        onClicked: root.expanded = !root.expanded

        RowLayout {
            id: compactLayout
            anchors.centerIn: parent
            spacing: Kirigami.Units.smallSpacing

            PlasmaComponents3.Label {
                text: (compactRoot.todayData.ratio * 100).toFixed(root.decimalPlaces) + "%"
                font.weight: Font.DemiBold
                font.features: ({ "tnum": 1 })
            }

            Rectangle {
                visible: !root.isVerticalPanel
                implicitWidth: Kirigami.Units.gridUnit * 2.5
                implicitHeight: 6
                radius: height / 2
                color: Qt.alpha(Kirigami.Theme.textColor, 0.16)

                Rectangle {
                    width: compactRoot.todayData.ratio > 0 ? Math.min(parent.width, Math.max(height, parent.width * compactRoot.todayData.ratio)) : 0
                    height: parent.height
                    radius: parent.radius
                    antialiasing: true
                    color: root.barEndColor(0)
                }
            }
        }
    }

    fullRepresentation: Item {
        id: fullRoot

        Layout.minimumWidth: Kirigami.Units.gridUnit * 13
        Layout.minimumHeight: contentColumn.implicitHeight + Kirigami.Units.largeSpacing * 2
        Layout.preferredWidth: Kirigami.Units.gridUnit * 19
        Layout.preferredHeight: contentColumn.implicitHeight + Kirigami.Units.largeSpacing * 2

        // Crisp GPU-antialiased card background (avoids jagged Plasma SVG theme corners)
        Rectangle {
            visible: !root.inPanel && root.bgOpacity > 0
            anchors.fill: parent
            radius: root.cornerRadius
            antialiasing: true
            color: Qt.alpha(root.themeBg, root.bgOpacity)
            border.width: 1
            border.color: root.holidayBorderHex ? Qt.alpha(root.holidayBorderHex, 0.34) : root.themeBorder
        }

        // Lazy-loaded seasonal overlay (zero SceneGraph/CPU cost outside holiday dates)
        Loader {
            id: holidayLoader
            anchors.fill: parent
            active: !root.inPanel && root.activeHoliday.length > 0
            source: {
                if (root.activeHoliday === "newyear_eve") return Qt.resolvedUrl("NewYearEveEffect.qml");
                if (root.activeHoliday === "newyear") return Qt.resolvedUrl("NewYearEffect.qml");
                if (root.activeHoliday === "spring_festival") return Qt.resolvedUrl("SpringFestivalEffect.qml");
                if (root.activeHoliday === "dragon_boat") return Qt.resolvedUrl("DragonBoatEffect.qml");
                if (root.activeHoliday === "halloween") return Qt.resolvedUrl("HalloweenEffect.qml");
                if (root.activeHoliday === "christmas") return Qt.resolvedUrl("ChristmasEffect.qml");
                return "";
            }
            onLoaded: {
                if (!item) return;
                item.cornerRadius = Qt.binding(function() { return root.cornerRadius; });
                item.activeAnimating = Qt.binding(function() { return root.visible; });
                if (root.activeHoliday === "newyear_eve") {
                    item.isFinalHour = Qt.binding(function() { return root.nyeCountdown ? root.nyeCountdown.isFinalHour : false; });
                }
            }
        }

        ColumnLayout {
            id: contentColumn
            anchors.fill: parent
            anchors.margins: Kirigami.Units.largeSpacing
            spacing: Kirigami.Units.mediumSpacing

            // Optional Date & Clock Header
            RowLayout {
                visible: root.showHeader
                Layout.fillWidth: true
                Layout.bottomMargin: Kirigami.Units.smallSpacing
                spacing: Kirigami.Units.smallSpacing

                PlasmaComponents3.Label {
                    text: root.headerInfo ? root.headerInfo.dateText : ""
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 0.95
                    font.weight: Font.Medium
                    color: root.themeText
                    opacity: 0.78
                    elide: Text.ElideRight
                    Layout.fillWidth: true
                }

                Rectangle {
                    implicitWidth: 6
                    implicitHeight: 6
                    radius: 3
                    color: root.barStartColor(0)
                    opacity: 0.9
                }

                PlasmaComponents3.Label {
                    text: root.headerInfo ? root.headerInfo.timeText : ""
                    font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.05
                    font.weight: Font.Bold
                    color: root.themeText
                    font.features: ({ "tnum": 1 })
                }
            }

            // Subtle divider when header is visible
            Rectangle {
                visible: root.showHeader
                Layout.fillWidth: true
                Layout.bottomMargin: Kirigami.Units.smallSpacing
                implicitHeight: 1
                color: Qt.alpha(root.themeText, 0.10)
            }

            // Live New Year's Eve countdown pill (shown only on Dec 31)
            Rectangle {
                visible: root.nyeCountdown !== null
                Layout.fillWidth: true
                implicitHeight: nyeRow.implicitHeight + Kirigami.Units.smallSpacing * 1.5
                radius: height / 2
                antialiasing: true
                color: Qt.rgba(0.99, 0.83, 0.30, 0.14)
                border.width: 1
                border.color: Qt.rgba(0.99, 0.83, 0.30, 0.34)

                RowLayout {
                    id: nyeRow
                    anchors.centerIn: parent
                    spacing: Kirigami.Units.smallSpacing

                    Rectangle {
                        implicitWidth: 6
                        implicitHeight: 6
                        radius: 3
                        color: "#FCD34D"
                    }

                    PlasmaComponents3.Label {
                        text: root.nyeCountdown ? root.nyeCountdown.text : ""
                        font.pointSize: Kirigami.Theme.smallFont.pointSize * 1.05
                        font.weight: Font.Bold
                        font.features: ({ "tnum": 1 })
                        color: "#FDE68A"
                    }
                }
            }

            // Progress Rows (fixed 5-slot model so delegates are never recreated on tick)
            Repeater {
                model: 5

                delegate: Rectangle {
                    id: rowCard
                    required property int index
                    readonly property var period: index < root.periodsData.length ? root.periodsData[index] : null
                    readonly property int colorIdx: period ? period.colorIndex : 0
                    readonly property real ratioVal: period ? period.ratio : 0
                    readonly property string detailStr: period ? root.formatDetail(period) : ""
                    readonly property bool hovered: rowHover.hovered

                    visible: period !== null
                    Layout.fillWidth: true
                    implicitHeight: rowLayout.implicitHeight + Kirigami.Units.smallSpacing * 2
                    radius: Kirigami.Units.smallSpacing * 1.5
                    color: hovered ? Qt.alpha(root.themeText, 0.06) : "transparent"

                    Behavior on color {
                        ColorAnimation { duration: Kirigami.Units.shortDuration }
                    }

                    HoverHandler {
                        id: rowHover
                    }

                    ColumnLayout {
                        id: rowLayout
                        anchors.fill: parent
                        anchors.margins: Kirigami.Units.smallSpacing
                        spacing: Kirigami.Units.smallSpacing

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: Kirigami.Units.smallSpacing

                            // Accent indicator dot
                            Rectangle {
                                implicitWidth: 7
                                implicitHeight: 7
                                radius: 3.5
                                color: root.barEndColor(rowCard.colorIdx)
                            }

                            PlasmaComponents3.Label {
                                text: rowCard.period ? rowCard.period.label : ""
                                font.weight: Font.DemiBold
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.02
                                color: root.themeText
                            }

                            PlasmaComponents3.Label {
                                visible: rowCard.detailStr.length > 0
                                text: rowCard.detailStr
                                font.pointSize: Kirigami.Theme.smallFont.pointSize
                                color: root.themeText
                                opacity: 0.65
                                elide: Text.ElideRight
                                Layout.fillWidth: true
                            }

                            Item {
                                visible: rowCard.detailStr.length === 0
                                Layout.fillWidth: true
                            }

                            PlasmaComponents3.Label {
                                text: (rowCard.ratioVal * 100).toFixed(root.decimalPlaces) + "%"
                                font.weight: Font.Bold
                                font.pointSize: Kirigami.Theme.defaultFont.pointSize * 1.02
                                font.features: ({ "tnum": 1 })
                                color: rowCard.hovered ? root.barEndColor(rowCard.colorIdx) : root.themeText
                            }
                        }

                        // Progress Track (no clip: true needed, keeps SceneGraph batching intact)
                        Rectangle {
                            id: track
                            Layout.fillWidth: true
                            implicitHeight: root.barHeight
                            radius: height / 2
                            antialiasing: true
                            color: root.themeTrack

                            // Filled Bar
                            Rectangle {
                                id: fillBar
                                readonly property real targetWidth: track.width * rowCard.ratioVal
                                width: rowCard.ratioVal > 0 ? Math.min(track.width, Math.max(height, targetWidth)) : 0
                                height: parent.height
                                radius: parent.radius
                                antialiasing: true

                                gradient: Gradient {
                                    orientation: Gradient.Horizontal
                                    GradientStop {
                                        position: 0.0
                                        color: root.barStartColor(rowCard.colorIdx)
                                    }
                                    GradientStop {
                                        position: 1.0
                                        color: root.barEndColor(rowCard.colorIdx)
                                    }
                                }
                            }
                        }
                    }
                }
            }
        }
    }
}
