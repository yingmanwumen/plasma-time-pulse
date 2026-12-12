pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating

    enabled: false

    // Warm champagne gold celebratory glow
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.35, 58)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.99, 0.80, 0.25, 0.16) }
            GradientStop { position: 1.0; color: Qt.rgba(0.99, 0.80, 0.25, 0.0) }
        }
    }

    // Celebratory firework bursts (3 gentle bursts)
    Item {
        id: burstsLayer
        anchors.fill: parent
        anchors.margins: Math.max(12, rootItem.cornerRadius * 0.6)

        readonly property var bursts: [
            { xFrac: 0.24, yFrac: 0.30, radius: 30, color: "#FBBF24", dur: 2500, pause: 1600, delay: 200 },
            { xFrac: 0.76, yFrac: 0.28, radius: 32, color: "#FB7185", dur: 2600, pause: 1800, delay: 1300 },
            { xFrac: 0.52, yFrac: 0.56, radius: 28, color: "#38BDF8", dur: 2400, pause: 1900, delay: 2400 }
        ]

        Repeater {
            model: burstsLayer.bursts.length

            delegate: Item {
                id: bItem
                required property int index
                readonly property var spec: burstsLayer.bursts[index]
                property real phase: 0.0

                x: spec.xFrac * burstsLayer.width
                y: spec.yFrac * burstsLayer.height

                SequentialAnimation on phase {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    PauseAnimation { duration: bItem.spec.delay }
                    NumberAnimation { from: 0.0; to: 1.0; duration: bItem.spec.dur; easing.type: Easing.OutCubic }
                    PauseAnimation { duration: bItem.spec.pause }
                }

                Repeater {
                    model: 8

                    delegate: Rectangle {
                        required property int index
                        readonly property real angle: (index / 8.0) * Math.PI * 2.0
                        readonly property real dist: bItem.phase * bItem.spec.radius
                        readonly property real sz: 3.5 * (1.0 - bItem.phase * 0.4)

                        x: Math.cos(angle) * dist - sz / 2
                        y: Math.sin(angle) * dist + bItem.phase * bItem.phase * 7.0 - sz / 2
                        width: sz
                        height: sz
                        radius: sz / 2
                        antialiasing: true
                        color: bItem.spec.color
                        opacity: bItem.phase > 0.02 && bItem.phase < 0.98
                            ? Math.sin(bItem.phase * Math.PI) * 0.65
                            : 0.0
                    }
                }
            }
        }
    }

    // Falling festive confetti ribbons
    Item {
        id: confettiLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 6
        anchors.bottomMargin: 6

        readonly property var pieces: [
            { xFrac: 0.08, w: 5, h: 2.5, color: "#FCD34D", alpha: 0.55, dur: 6400, sway: 8,  startFrac: 0.12 },
            { xFrac: 0.19, w: 4, h: 2.5, color: "#FB7185", alpha: 0.50, dur: 7200, sway: 7,  startFrac: 0.52 },
            { xFrac: 0.32, w: 5, h: 2.5, color: "#38BDF8", alpha: 0.48, dur: 6800, sway: 9,  startFrac: 0.80 },
            { xFrac: 0.45, w: 4, h: 2.5, color: "#34D399", alpha: 0.48, dur: 7600, sway: 6,  startFrac: 0.28 },
            { xFrac: 0.58, w: 5, h: 2.5, color: "#FCD34D", alpha: 0.55, dur: 6200, sway: 8,  startFrac: 0.66 },
            { xFrac: 0.71, w: 4, h: 2.5, color: "#C084FC", alpha: 0.48, dur: 7400, sway: 7,  startFrac: 0.05 },
            { xFrac: 0.83, w: 5, h: 2.5, color: "#FB7185", alpha: 0.50, dur: 6600, sway: 8,  startFrac: 0.42 },
            { xFrac: 0.92, w: 4, h: 2.5, color: "#FDE68A", alpha: 0.52, dur: 7000, sway: 6,  startFrac: 0.88 }
        ]

        Repeater {
            model: confettiLayer.pieces.length

            delegate: Rectangle {
                id: conf
                required property int index
                readonly property var spec: confettiLayer.pieces[index]
                property real progress: spec.startFrac
                property real swayVal: 0

                width: spec.w
                height: spec.h
                radius: 1
                antialiasing: true
                color: spec.color
                rotation: progress * 360 * (index % 2 === 0 ? 1 : -1)

                x: Math.max(0, Math.min(confettiLayer.width - width, spec.xFrac * confettiLayer.width + swayVal))
                y: progress * Math.max(0, confettiLayer.height - height)
                opacity: {
                    var edge = 1.0;
                    if (progress < 0.12) edge = progress / 0.12;
                    else if (progress > 0.85) edge = (1.0 - progress) / 0.15;
                    return Math.max(0, Math.min(1, edge)) * spec.alpha;
                }

                SequentialAnimation on progress {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: conf.spec.startFrac
                        to: 1.0
                        duration: Math.max(200, Math.round((1.0 - conf.spec.startFrac) * conf.spec.dur))
                    }
                    NumberAnimation {
                        from: 0.0
                        to: conf.spec.startFrac
                        duration: Math.max(200, Math.round(conf.spec.startFrac * conf.spec.dur))
                    }
                }

                SequentialAnimation on swayVal {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation { from: -conf.spec.sway; to: conf.spec.sway; duration: 2400; easing.type: Easing.InOutSine }
                    NumberAnimation { from: conf.spec.sway; to: -conf.spec.sway; duration: 2400; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
