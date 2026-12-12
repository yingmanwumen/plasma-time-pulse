pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating
    property bool isFinalHour: false

    enabled: false

    // Warm golden midnight aurora sheen (top & bottom)
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.42, 72)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.99, 0.83, 0.30, rootItem.isFinalHour ? 0.22 : 0.14) }
            GradientStop { position: 0.55; color: Qt.rgba(0.98, 0.44, 0.52, rootItem.isFinalHour ? 0.09 : 0.05) }
            GradientStop { position: 1.0; color: Qt.rgba(0.99, 0.83, 0.30, 0.0) }
        }
    }

    Rectangle {
        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.25, 42)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.99, 0.83, 0.30, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0.99, 0.83, 0.30, rootItem.isFinalHour ? 0.14 : 0.08) }
        }
    }

    // Multi-burst radial fireworks across the card
    Item {
        id: fireworksLayer
        anchors.fill: parent
        anchors.margins: Math.max(12, rootItem.cornerRadius * 0.6)

        readonly property var bursts: [
            { xFrac: 0.20, yFrac: 0.26, radius: 34, color: "#FCD34D", secondary: "#FEF08A", dur: 2200, pause: 900,  delay: 0 },
            { xFrac: 0.78, yFrac: 0.22, radius: 38, color: "#FB7185", secondary: "#FCD34D", dur: 2400, pause: 1100, delay: 700 },
            { xFrac: 0.50, yFrac: 0.42, radius: 42, color: "#38BDF8", secondary: "#E0F2FE", dur: 2500, pause: 1200, delay: 1400 },
            { xFrac: 0.84, yFrac: 0.68, radius: 32, color: "#C084FC", secondary: "#F5D0FE", dur: 2100, pause: 1300, delay: 2000 },
            { xFrac: 0.18, yFrac: 0.72, radius: 30, color: "#34D399", secondary: "#FCD34D", dur: 2300, pause: 1000, delay: 2700 }
        ]

        Repeater {
            model: fireworksLayer.bursts.length

            delegate: Item {
                id: burstItem
                required property int index
                readonly property var spec: fireworksLayer.bursts[index]
                property real phase: 0.0

                x: spec.xFrac * fireworksLayer.width
                y: spec.yFrac * fireworksLayer.height

                SequentialAnimation on phase {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    PauseAnimation { duration: burstItem.spec.delay }
                    NumberAnimation {
                        from: 0.0
                        to: 1.0
                        duration: rootItem.isFinalHour ? Math.round(burstItem.spec.dur * 0.78) : burstItem.spec.dur
                        easing.type: Easing.OutCubic
                    }
                    PauseAnimation {
                        duration: rootItem.isFinalHour ? Math.round(burstItem.spec.pause * 0.55) : burstItem.spec.pause
                    }
                }

                // Bright center flash at burst ignition
                Rectangle {
                    readonly property real flashSize: 16 * Math.min(1.0, burstItem.phase * 4.0)
                    x: -flashSize / 2
                    y: -flashSize / 2
                    width: flashSize
                    height: flashSize
                    radius: flashSize / 2
                    color: burstItem.spec.secondary
                    opacity: burstItem.phase < 0.25 ? (1.0 - burstItem.phase / 0.25) * 0.75 : 0.0
                }

                // 10 radial sparks per firework burst with gentle gravity droop
                Repeater {
                    model: 10

                    delegate: Rectangle {
                        id: spark
                        required property int index
                        readonly property real angle: (index / 10.0) * Math.PI * 2.0 + (burstItem.index * 0.31)
                        readonly property real dist: burstItem.phase * burstItem.spec.radius
                        readonly property real droop: burstItem.phase * burstItem.phase * 10.0
                        readonly property real sz: (index % 2 === 0 ? 4.0 : 3.0) * (1.0 - burstItem.phase * 0.45)

                        x: Math.cos(angle) * dist - sz / 2
                        y: Math.sin(angle) * dist + droop - sz / 2
                        width: sz
                        height: sz
                        radius: sz / 2
                        antialiasing: true
                        color: index % 3 === 0 ? burstItem.spec.secondary : burstItem.spec.color
                        opacity: {
                            if (burstItem.phase <= 0.01 || burstItem.phase >= 0.99) return 0.0;
                            if (burstItem.phase < 0.12) return (burstItem.phase / 0.12) * 0.85;
                            return Math.max(0.0, (1.0 - (burstItem.phase - 0.12) / 0.88)) * 0.85;
                        }
                    }
                }
            }
        }
    }

    // Rising champagne gold sparkles
    Item {
        id: sparkleLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 8
        anchors.bottomMargin: 8

        readonly property var sparkles: [
            { xFrac: 0.10, size: 3.0, alpha: 0.55, dur: 5200, startFrac: 0.15 },
            { xFrac: 0.28, size: 2.5, alpha: 0.45, dur: 6400, startFrac: 0.62 },
            { xFrac: 0.44, size: 3.5, alpha: 0.60, dur: 4800, startFrac: 0.35 },
            { xFrac: 0.60, size: 2.5, alpha: 0.42, dur: 6900, startFrac: 0.82 },
            { xFrac: 0.74, size: 3.0, alpha: 0.55, dur: 5500, startFrac: 0.20 },
            { xFrac: 0.88, size: 3.5, alpha: 0.50, dur: 5900, startFrac: 0.70 }
        ]

        Repeater {
            model: sparkleLayer.sparkles.length

            delegate: Rectangle {
                id: dot
                required property int index
                readonly property var spec: sparkleLayer.sparkles[index]
                property real progress: spec.startFrac

                width: spec.size
                height: spec.size
                radius: width / 2
                antialiasing: true
                color: index % 2 === 0 ? "#FDE68A" : "#FFFFFF"

                x: spec.xFrac * Math.max(0, sparkleLayer.width - width)
                y: (1.0 - progress) * Math.max(0, sparkleLayer.height - height)
                opacity: {
                    var edge = 1.0;
                    if (progress < 0.15) edge = progress / 0.15;
                    else if (progress > 0.82) edge = (1.0 - progress) / 0.18;
                    return Math.max(0, Math.min(1, edge)) * spec.alpha;
                }

                SequentialAnimation on progress {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: dot.spec.startFrac
                        to: 1.0
                        duration: Math.max(200, Math.round((1.0 - dot.spec.startFrac) * dot.spec.dur))
                    }
                    NumberAnimation {
                        from: 0.0
                        to: dot.spec.startFrac
                        duration: Math.max(200, Math.round(dot.spec.startFrac * dot.spec.dur))
                    }
                }
            }
        }
    }
}
