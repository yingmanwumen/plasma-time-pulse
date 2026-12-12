pragma ComponentBehavior: Bound
import QtQuick

Item {
    id: rootItem

    required property real cornerRadius
    required property bool activeAnimating

    enabled: false

    // Serene bamboo-jade mist at top and river shimmer at bottom
    Rectangle {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.32, 52)
        radius: rootItem.cornerRadius
        antialiasing: true

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.20, 0.83, 0.60, 0.14) }
            GradientStop { position: 1.0; color: Qt.rgba(0.20, 0.83, 0.60, 0.0) }
        }
    }

    // Gentle rippling jade water shimmer along bottom rim
    Rectangle {
        id: waveGlow
        property real pulse: 0.0

        anchors.bottom: parent.bottom
        anchors.left: parent.left
        anchors.right: parent.right
        height: Math.min(parent.height * 0.24, 38)
        radius: rootItem.cornerRadius
        antialiasing: true

        SequentialAnimation on pulse {
            running: rootItem.activeAnimating
            loops: Animation.Infinite
            NumberAnimation { from: 0.0; to: 1.0; duration: 3200; easing.type: Easing.InOutSine }
            NumberAnimation { from: 1.0; to: 0.0; duration: 3200; easing.type: Easing.InOutSine }
        }

        gradient: Gradient {
            GradientStop { position: 0.0; color: Qt.rgba(0.06, 0.72, 0.51, 0.0) }
            GradientStop { position: 1.0; color: Qt.rgba(0.06, 0.72, 0.51, 0.10 + waveGlow.pulse * 0.08) }
        }
    }

    // Drifting bamboo / reed leaf motes
    Item {
        id: leafLayer
        anchors.fill: parent
        anchors.leftMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.rightMargin: Math.max(10, rootItem.cornerRadius * 0.55)
        anchors.topMargin: 8
        anchors.bottomMargin: 8

        readonly property var leaves: [
            { yFrac: 0.14, w: 8, h: 3, color: "#34D399", alpha: 0.45, dur: 9200,  bob: 6, startFrac: 0.08 },
            { yFrac: 0.30, w: 6, h: 2.5, color: "#A7F3D0", alpha: 0.38, dur: 10800, bob: 5, startFrac: 0.48 },
            { yFrac: 0.48, w: 9, h: 3, color: "#10B981", alpha: 0.42, dur: 8600,  bob: 7, startFrac: 0.76 },
            { yFrac: 0.66, w: 7, h: 2.5, color: "#6EE7B7", alpha: 0.40, dur: 9800,  bob: 6, startFrac: 0.24 },
            { yFrac: 0.82, w: 8, h: 3, color: "#34D399", alpha: 0.44, dur: 9000,  bob: 5, startFrac: 0.62 },
            { yFrac: 0.22, w: 6, h: 2.5, color: "#A7F3D0", alpha: 0.34, dur: 11400, bob: 4, startFrac: 0.88 },
            { yFrac: 0.74, w: 7, h: 2.5, color: "#10B981", alpha: 0.38, dur: 10200, bob: 5, startFrac: 0.36 }
        ]

        Repeater {
            model: leafLayer.leaves.length

            delegate: Rectangle {
                id: leaf
                required property int index
                readonly property var spec: leafLayer.leaves[index]
                property real progress: spec.startFrac
                property real bobVal: 0

                width: spec.w
                height: spec.h
                radius: height / 2
                antialiasing: true
                color: spec.color
                rotation: -14 + bobVal * 2.2

                x: progress * Math.max(0, leafLayer.width - width)
                y: Math.max(0, Math.min(leafLayer.height - height, spec.yFrac * leafLayer.height + bobVal))
                opacity: {
                    var edge = 1.0;
                    if (progress < 0.14) edge = progress / 0.14;
                    else if (progress > 0.84) edge = (1.0 - progress) / 0.16;
                    return Math.max(0, Math.min(1, edge)) * spec.alpha;
                }

                SequentialAnimation on progress {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation {
                        from: leaf.spec.startFrac
                        to: 1.0
                        duration: Math.max(200, Math.round((1.0 - leaf.spec.startFrac) * leaf.spec.dur))
                    }
                    NumberAnimation {
                        from: 0.0
                        to: leaf.spec.startFrac
                        duration: Math.max(200, Math.round(leaf.spec.startFrac * leaf.spec.dur))
                    }
                }

                SequentialAnimation on bobVal {
                    running: rootItem.activeAnimating
                    loops: Animation.Infinite
                    NumberAnimation { from: -leaf.spec.bob; to: leaf.spec.bob; duration: 2800; easing.type: Easing.InOutSine }
                    NumberAnimation { from: leaf.spec.bob; to: -leaf.spec.bob; duration: 2800; easing.type: Easing.InOutSine }
                }
            }
        }
    }
}
