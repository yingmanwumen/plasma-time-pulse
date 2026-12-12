pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating

    enabled: false

    // Warm crimson & gold festive top glow
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.40, 64)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.94, 0.27, 0.27, 0.18) }
            GradientStop { position: 0.6; color: Qt.rgba(0.96, 0.62, 0.04, 0.06) }
            GradientStop { position: 1.0; color: Qt.rgba(0.94, 0.27, 0.27, 0.0) }
        }
    }

    // Two subtle swaying red-gold lanterns in top corners
    Repeater {
        model: 2

        delegate: Item {
            id: lantern
            required property int index
            property real swayAngle: index === 0 ? -4 : 4

            width: 16
            height: 28
            x: index === 0 ? Math.max(12, rootItem.cornerRadius * 0.7) : Math.max(0, rootItem.width - Math.max(12, rootItem.cornerRadius * 0.7) - width)
            y: 3
            transformOrigin: Item.Top
            rotation: swayAngle
            opacity: 0.72

            SequentialAnimation on swayAngle {
                running: rootItem.activeAnimating
                loops: Animation.Infinite
                NumberAnimation { from: lantern.index === 0 ? -4 : 4; to: lantern.index === 0 ? 4 : -4; duration: 2400; easing.type: Easing.InOutSine }
                NumberAnimation { from: lantern.index === 0 ? 4 : -4; to: lantern.index === 0 ? -4 : 4; duration: 2400; easing.type: Easing.InOutSine }
            }

            // Soft lantern halo
            Rectangle {
                anchors.centerIn: lanternBody
                width: 24
                height: 24
                radius: 12
                color: Qt.rgba(0.96, 0.35, 0.25, 0.22)
            }

            // Top cord & gold cap
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 0
                width: 1.5
                height: 4
                color: "#FBBF24"
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 4
                width: 7
                height: 2
                radius: 1
                color: "#FBBF24"
            }

            // Lantern body
            Rectangle {
                id: lanternBody
                anchors.horizontalCenter: parent.horizontalCenter
                y: 6
                width: 13
                height: 12
                radius: 6
                antialiasing: true
                gradient: Gradient {
                    GradientStop { position: 0.0; color: "#EF4444" }
                    GradientStop { position: 1.0; color: "#B91C1C" }
                }
                border.width: 0.8
                border.color: Qt.alpha("#FCD34D", 0.6)
            }

            // Bottom gold cap & tassel
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 18
                width: 6
                height: 2
                radius: 1
                color: "#FBBF24"
            }
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 20
                width: 2
                height: 7
                radius: 1
                color: "#F59E0B"
            }
        }
    }

    // Rising golden embers / festive sparks
    Item {
        id: emberLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 8
        anchors.bottomMargin: 8

        readonly property var embers: [
            { xFrac: 0.12, size: 3.0, color: "#FCD34D", alpha: 0.50, dur: 6200, startFrac: 0.10 },
            { xFrac: 0.24, size: 2.5, color: "#FB7185", alpha: 0.45, dur: 7400, startFrac: 0.55 },
            { xFrac: 0.37, size: 3.5, color: "#FBBF24", alpha: 0.55, dur: 5600, startFrac: 0.82 },
            { xFrac: 0.49, size: 2.5, color: "#FDE68A", alpha: 0.42, dur: 6900, startFrac: 0.28 },
            { xFrac: 0.62, size: 3.0, color: "#F87171", alpha: 0.48, dur: 6400, startFrac: 0.68 },
            { xFrac: 0.75, size: 3.5, color: "#FCD34D", alpha: 0.55, dur: 5800, startFrac: 0.18 },
            { xFrac: 0.88, size: 2.5, color: "#FBBF24", alpha: 0.46, dur: 7100, startFrac: 0.45 }
        ]

        Repeater {
            model: emberLayer.embers.length

            delegate: Rectangle {
                id: ember
                required property int index
                readonly property var spec: emberLayer.embers[index]
                property real progress: spec.startFrac

                width: spec.size
                height: spec.size
                radius: width / 2
                antialiasing: true
                color: spec.color

                x: spec.xFrac * Math.max(0, emberLayer.width - width)
                y: (1.0 - progress) * Math.max(0, emberLayer.height - height)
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
                        from: ember.spec.startFrac
                        to: 1.0
                        duration: Math.max(200, Math.round((1.0 - ember.spec.startFrac) * ember.spec.dur))
                    }
                    NumberAnimation {
                        from: 0.0
                        to: ember.spec.startFrac
                        duration: Math.max(200, Math.round(ember.spec.startFrac * ember.spec.dur))
                    }
                }
            }
        }
    }
}
