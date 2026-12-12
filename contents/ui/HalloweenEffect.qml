pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating

    enabled: false

    // Eerie violet top mist & pumpkin-amber bottom glow
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.42, 66)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.49, 0.23, 0.93, 0.18) }
            GradientStop { position: 1.0; color: Qt.rgba(0.49, 0.23, 0.93, 0.0) }
        }
    }

    Rectangle {
        id: pumpkinGlow
        property real flicker: 0.0

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.26, 40)
        radius: rootItem.cornerRadius
        antialiasing: true

        SequentialAnimation on flicker {
            running: rootItem.activeAnimating
            loops: Animation.Infinite
            NumberAnimation { from: 0.0; to: 1.0; duration: 2100; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.0; to: 0.2; duration: 1500; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.2; to: 0.85; duration: 1700; easing.type: Easing.InOutSine }
            NumberAnimation { from: 0.85; to: 0.0; duration: 2300; easing.type: Easing.InOutSine }
        }

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.98, 0.45, 0.09, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0.98, 0.45, 0.09, 0.08 + pumpkinGlow.flicker * 0.09) }
        }
    }

    // Floating ghostly wisps & glowing pumpkin embers
    Item {
        id: wispLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 8
        anchors.bottomMargin: 8

        readonly property var wisps: [
            { xFrac: 0.10, yFrac: 0.24, size: 7, color: "#C084FC", alpha: 0.42, bob: 8, dur: 3800, pulseDur: 3100 },
            { xFrac: 0.24, yFrac: 0.68, size: 5, color: "#F97316", alpha: 0.50, bob: 6, dur: 3200, pulseDur: 2600 },
            { xFrac: 0.40, yFrac: 0.34, size: 8, color: "#A855F7", alpha: 0.36, bob: 9, dur: 4300, pulseDur: 3500 },
            { xFrac: 0.56, yFrac: 0.78, size: 5, color: "#FB923C", alpha: 0.48, bob: 7, dur: 3400, pulseDur: 2800 },
            { xFrac: 0.72, yFrac: 0.26, size: 7, color: "#D8B4FE", alpha: 0.40, bob: 8, dur: 4000, pulseDur: 3300 },
            { xFrac: 0.86, yFrac: 0.60, size: 6, color: "#F97316", alpha: 0.48, bob: 7, dur: 3600, pulseDur: 2900 },
            { xFrac: 0.32, yFrac: 0.16, size: 4, color: "#FDBA74", alpha: 0.42, bob: 5, dur: 3000, pulseDur: 2400 },
            { xFrac: 0.64, yFrac: 0.48, size: 4, color: "#C084FC", alpha: 0.38, bob: 6, dur: 3500, pulseDur: 2700 }
        ]

        Repeater {
            model: wispLayer.wisps.length

            delegate: Item {
                id: wisp
                required property int index
                readonly property var spec: wispLayer.wisps[index]
                property real bobVal: 0
                property real glowPulse: 0.5

                x: spec.xFrac * Math.max(0, wispLayer.width - spec.size * 2)
                y: Math.max(0, Math.min(wispLayer.height - spec.size * 2, spec.yFrac * wispLayer.height + bobVal))
                width: spec.size * 2
                height: spec.size * 2

                SequentialAnimation on bobVal {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation { from: -wisp.spec.bob; to: wisp.spec.bob; duration: wisp.spec.dur; easing.type: Easing.InOutSine }
                    NumberAnimation { from: wisp.spec.bob; to: -wisp.spec.bob; duration: wisp.spec.dur; easing.type: Easing.InOutSine }
                }

                SequentialAnimation on glowPulse {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation { from: 0.25; to: 1.0; duration: wisp.spec.pulseDur; easing.type: Easing.InOutSine }
                    NumberAnimation { from: 1.0; to: 0.25; duration: wisp.spec.pulseDur; easing.type: Easing.InOutSine }
                }

                // Soft outer aura
                Rectangle {
                    anchors.centerIn: parent
                    width: wisp.spec.size * 2.0
                    height: wisp.spec.size * 2.0
                    radius: width / 2
                    color: Qt.alpha(wisp.spec.color, 0.25)
                    opacity: wisp.glowPulse * wisp.spec.alpha
                }

                // Core orb
                Rectangle {
                    anchors.centerIn: parent
                    width: wisp.spec.size * 0.75
                    height: wisp.spec.size * 0.75
                    radius: width / 2
                    antialiasing: true
                    color: wisp.spec.color
                    opacity: wisp.glowPulse * wisp.spec.alpha * 1.2
                }
            }
        }
    }
}
