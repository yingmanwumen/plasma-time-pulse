pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating

    enabled: false

    // Subtle frosty top sheen
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.35, 56)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.85, 0.94, 1.0, 0.13) }
            GradientStop { position: 1.0; color: Qt.rgba(0.85, 0.94, 1.0, 0.0) }
        }
    }

    // Festive fairy lights along the top inner rim
    Item {
        id: lightsRow
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.topMargin: 5
        anchors.leftMargin: Math.max(14, rootItem.cornerRadius)
        anchors.rightMargin: Math.max(14, rootItem.cornerRadius)
        height: 10

        readonly property var bulbColors: [
            "#FB7185", "#FCD34D", "#34D399", "#7DD3FC",
            "#FCD34D", "#FB7185", "#7DD3FC", "#34D399", "#FCD34D"
        ]

        Repeater {
            model: lightsRow.bulbColors.length

            delegate: Item {
                id: bulbWrap
                required property int index
                readonly property color bulbColor: lightsRow.bulbColors[index]
                readonly property real frac: lightsRow.bulbColors.length > 1
                    ? index / (lightsRow.bulbColors.length - 1)
                    : 0.5

                x: frac * Math.max(0, lightsRow.width - width)
                y: Math.sin(frac * Math.PI) * 2.5
                width: 8
                height: 8

                Rectangle {
                    anchors.centerIn: parent
                    width: 8
                    height: 8
                    radius: 4
                    color: Qt.alpha(bulbWrap.bulbColor, 0.28)
                    opacity: bulbCore.opacity
                }

                Rectangle {
                    id: bulbCore
                    anchors.centerIn: parent
                    width: 3.5
                    height: 3.5
                    radius: 1.75
                    antialiasing: true
                    color: bulbWrap.bulbColor
                    opacity: bulbWrap.index % 2 === 0 ? 0.92 : 0.42

                    SequentialAnimation on opacity {
                        running: rootItem.activeAnimating
                        loops: Animation.Infinite
                        NumberAnimation {
                            from: bulbWrap.index % 2 === 0 ? 0.92 : 0.42
                            to: bulbWrap.index % 2 === 0 ? 0.42 : 0.92
                            duration: 1300
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            from: bulbWrap.index % 2 === 0 ? 0.42 : 0.92
                            to: bulbWrap.index % 2 === 0 ? 0.92 : 0.42
                            duration: 1300
                            easing.type: Easing.InOutSine
                        }
                    }
                }
            }
        }
    }

    // Gentle falling snowflakes (pure GPU-batched circles, no heavy ParticleSystem)
    Item {
        id: snowLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 6
        anchors.bottomMargin: 6

        readonly property var flakes: [
            { xFrac: 0.06, size: 3.5, alpha: 0.45, dur: 7600, sway: 7,  swayDur: 3100, startFrac: 0.10 },
            { xFrac: 0.14, size: 5.0, alpha: 0.62, dur: 6200, sway: 10, swayDur: 2700, startFrac: 0.55 },
            { xFrac: 0.22, size: 3.0, alpha: 0.35, dur: 9400, sway: 6,  swayDur: 3600, startFrac: 0.80 },
            { xFrac: 0.31, size: 4.5, alpha: 0.55, dur: 6900, sway: 9,  swayDur: 2900, startFrac: 0.25 },
            { xFrac: 0.39, size: 3.5, alpha: 0.40, dur: 8500, sway: 8,  swayDur: 3300, startFrac: 0.68 },
            { xFrac: 0.47, size: 5.5, alpha: 0.65, dur: 5800, sway: 11, swayDur: 2500, startFrac: 0.02 },
            { xFrac: 0.54, size: 3.0, alpha: 0.32, dur: 10200, sway: 6, swayDur: 3900, startFrac: 0.42 },
            { xFrac: 0.62, size: 4.0, alpha: 0.50, dur: 7300, sway: 9,  swayDur: 3000, startFrac: 0.88 },
            { xFrac: 0.70, size: 5.0, alpha: 0.58, dur: 6400, sway: 10, swayDur: 2600, startFrac: 0.33 },
            { xFrac: 0.77, size: 3.0, alpha: 0.36, dur: 9100, sway: 7,  swayDur: 3500, startFrac: 0.74 },
            { xFrac: 0.84, size: 4.5, alpha: 0.52, dur: 6800, sway: 8,  swayDur: 2800, startFrac: 0.16 },
            { xFrac: 0.92, size: 3.5, alpha: 0.44, dur: 8200, sway: 7,  swayDur: 3200, startFrac: 0.60 },
            { xFrac: 0.27, size: 2.5, alpha: 0.28, dur: 11000, sway: 5, swayDur: 4100, startFrac: 0.48 },
            { xFrac: 0.66, size: 2.5, alpha: 0.30, dur: 10600, sway: 5, swayDur: 4000, startFrac: 0.92 }
        ]

        Repeater {
            model: snowLayer.flakes.length

            delegate: Rectangle {
                id: flake
                required property int index
                readonly property var spec: snowLayer.flakes[index]
                property real progress: spec.startFrac
                property real swayOffset: 0

                width: spec.size
                height: spec.size
                radius: width / 2
                antialiasing: true
                color: "#FFFFFF"

                x: Math.max(0, Math.min(snowLayer.width - width, spec.xFrac * snowLayer.width + swayOffset))
                y: progress * Math.max(0, snowLayer.height - height)

                // Smooth fade in at top & fade out at bottom
                opacity: {
                    var edgeFade = 1.0;
                    if (progress < 0.12) edgeFade = progress / 0.12;
                    else if (progress > 0.85) edgeFade = (1.0 - progress) / 0.15;
                    return Math.max(0, Math.min(1, edgeFade)) * spec.alpha;
                }

                SequentialAnimation on progress {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: flake.spec.startFrac
                        to: 1.0
                        duration: Math.max(200, Math.round((1.0 - flake.spec.startFrac) * flake.spec.dur))
                    }
                    NumberAnimation {
                        from: 0.0
                        to: flake.spec.startFrac
                        duration: Math.max(200, Math.round(flake.spec.startFrac * flake.spec.dur))
                    }
                }

                SequentialAnimation on swayOffset {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: -flake.spec.sway
                        to: flake.spec.sway
                        duration: flake.spec.swayDur
                        easing.type: Easing.InOutSine
                    }
                    NumberAnimation {
                        from: flake.spec.sway
                        to: -flake.spec.sway
                        duration: flake.spec.swayDur
                        easing.type: Easing.InOutSine
                    }
                }
            }
        }
    }
}
