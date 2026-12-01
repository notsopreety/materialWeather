import QtQuick
import QtQuick.Layouts
import QtQuick.Shapes
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins
import qs.DCommon.Widgets

DesktopPluginComponent {
    id: root

    // Configurable Settings from PluginData
    readonly property var rawShapeMode: pluginData.shapeMode ?? "pebble"
    readonly property int shapeMode: {
        if (rawShapeMode === "pill" || rawShapeMode === 2 || rawShapeMode === "2") return 2;
        if (rawShapeMode === "cookie" || rawShapeMode === 3 || rawShapeMode === "3") return 3;
        return 1;
    }

    property string tempUnit: pluginData.tempUnit ?? "celsius"
    property real backgroundOpacity: (pluginData.backgroundOpacity ?? 80) / 100
    property real cookieOpacity: (pluginData.cookieOpacity ?? 100) / 100
    property real cookieRotateSpeed: pluginData.cookieRotateSpeed ?? 18
    property string colorMode: pluginData.colorMode ?? "primary"
    property color customColor: pluginData.customColor ?? "#4fc3f7"
    property bool showHighLow: pluginData.showHighLow ?? true
    property bool showConditionText: pluginData.showConditionText ?? true
    property bool showSourceFooter: pluginData.showSourceFooter ?? true
    property bool cookieRotation: pluginData.cookieRotation ?? true

    // Fully fluid responsiveness for ANY user-defined size or aspect ratio
    minWidth: 80
    minHeight: 50
    implicitWidth: 240
    implicitHeight: 160

    // System Generated Material You (Matugen) Theme Color System
    property color accentColor: {
        switch (colorMode) {
        case "secondary":
            return Theme.secondary;
        case "custom":
            return customColor;
        default:
            return Theme.primary;
        }
    }

    property color containerBg: Theme.withAlpha(Theme.surfaceContainerHigh, root.backgroundOpacity)
    property color contentTextColor: root.accentColor

    Behavior on containerBg { ColorAnimation { duration: 400 } }
    Behavior on contentTextColor { ColorAnimation { duration: 400 } }
    Behavior on accentColor { ColorAnimation { duration: 400 } }
    Behavior on cookieOpacity { NumberAnimation { duration: 400; easing.type: Easing.InOutQuad } }

    // Weather Service Integration
    readonly property bool available: WeatherService.weather ? WeatherService.weather.available : false
    readonly property var weatherData: WeatherService.weather ?? {}

    Ref {
        service: WeatherService
    }

    // Temperature Formatting Helper (Celsius / Fahrenheit)
    function displayTemp(val) {
        if (val === undefined || val === null || isNaN(val)) return "--°";
        if (root.tempUnit === "fahrenheit") {
            return Math.round(val * 9 / 5 + 32) + "°";
        }
        return Math.round(val) + "°";
    }

    // Google Weather Icon Mapping Helper
    function getGoogleWeatherIcon(code, isDay) {
        let dayStr = isDay !== undefined ? isDay : true;
        if (code === 0) return dayStr ? "clear_day.svg" : "clear_night.svg";
        if (code === 1 || code === 2) return dayStr ? "partly_cloudy_day.svg" : "partly_cloudy_night.svg";
        if (code === 3) return "cloudy.svg";
        if (code >= 45 && code <= 48) return "haze_fog_dust_smoke.svg";
        if (code >= 51 && code <= 57) return "drizzle.svg";
        if ((code >= 61 && code <= 63) || code === 80 || code === 81) return dayStr ? "rain_with_sunny_light.svg" : "rain_with_cloudy_light.svg";
        if (code === 65 || code === 82) return "heavy_rain.svg";
        if (code === 66 || code === 67) return "icy.svg";
        if ((code >= 71 && code <= 77) || code === 85) return dayStr ? "snow_with_sunny_light.svg" : "snow_with_cloudy_light.svg";
        if (code === 75 || code === 86) return "heavy_snow.svg";
        if (code >= 95 && code <= 99) return "strong_thunderstorms.svg";
        return "cloudy.svg";
    }

    readonly property string currentGoogleIcon: getGoogleWeatherIcon(
        root.weatherData.wCode ?? 0,
        root.weatherData.isDay ?? true
    )

    // Material 3 Vector Path Generators
    function generateRotatedCapsulePath(w, h) {
        if (w <= 0 || h <= 0) return "";
        let cx = w / 2;
        let cy = h / 2;
        let size = Math.min(w, h);

        let R = size * 0.38;
        let d = size * 0.12;

        let angle = Math.PI / 4;
        let cosA = Math.cos(angle);
        let sinA = Math.sin(angle);

        let c1x = cx + d * cosA;
        let c1y = cy - d * sinA;
        let c2x = cx - d * cosA;
        let c2y = cy + d * sinA;

        let px = R * sinA;
        let py = R * cosA;

        let p1x = c1x - px, p1y = c1y - py;
        let p2x = c1x + px, p2y = c1y + py;
        let p3x = c2x + px, p3y = c2y + py;
        let p4x = c2x - px, p4y = c2y - py;

        return "M " + p1x + " " + p1y +
               " A " + R + " " + R + " 0 1 1 " + p2x + " " + p2y +
               " L " + p3x + " " + p3y +
               " A " + R + " " + R + " 0 1 1 " + p4x + " " + p4y +
               " Z";
    }

    function generateHorizontalPillPath(w, h) {
        if (w <= 0 || h <= 0) return "";
        let pr = h * 0.46;
        return "M " + pr + " " + (h * 0.04) +
               " H " + (w - pr) +
               " A " + pr + " " + pr + " 0 0 1 " + (w - pr) + " " + (h * 0.96) +
               " H " + pr +
               " A " + pr + " " + pr + " 0 0 1 " + pr + " " + (h * 0.04) +
               " Z";
    }

    // Main Content Container
    Item {
        id: container
        anchors.fill: parent

        // Dynamic Material 3 Vector Shape Background
        Shape {
            id: blobShape
            anchors.fill: parent
            layer.enabled: true
            layer.samples: 8
            layer.smooth: true

            ShapePath {
                fillColor: root.containerBg
                strokeColor: "transparent"
                strokeWidth: 0

                PathSvg {
                    path: {
                        let w = blobShape.width;
                        let h = blobShape.height;
                        if (w <= 0 || h <= 0) return "";
                        return root.shapeMode === 1
                            ? root.generateRotatedCapsulePath(w, h)
                            : root.generateHorizontalPillPath(w, h);
                    }
                }
            }
        }

        // ── Shape 1: Diagonal Pebble Layout ──
        Item {
            anchors.fill: parent
            visible: root.shapeMode === 1

            Text {
                id: tempText
                anchors {
                    top: parent.top
                    topMargin: Math.round(root.height * 0.12)
                    right: parent.right
                    rightMargin: Math.round(root.width * 0.16)
                    left: parent.horizontalCenter
                    bottom: parent.verticalCenter
                }

                text: root.displayTemp(root.weatherData.temp)
                font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                font.pixelSize: Math.round(Math.min(root.width, root.height) * 0.34)
                fontSizeMode: Text.Fit
                minimumPixelSize: 10
                font.weight: Font.Normal
                color: root.contentTextColor
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
                renderType: Text.NativeRendering
            }

            Image {
                id: weatherIcon
                anchors {
                    left: parent.left
                    leftMargin: Math.round(root.width * 0.14)
                    bottom: parent.bottom
                    bottomMargin: Math.round(root.height * 0.12)
                }

                width: Math.round(Math.min(root.width * 0.42, root.height * 0.42))
                height: Math.round(Math.min(root.width * 0.42, root.height * 0.42))
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true
                source: Qt.resolvedUrl("./assets/google-weather/" + root.currentGoogleIcon)
            }
        }

        // ── Shape 2: Horizontal Pill Stadium Layout ──
        Item {
            anchors.fill: parent
            visible: root.shapeMode === 2

            Image {
                id: pillIcon
                anchors {
                    left: parent.left
                    leftMargin: Math.round(root.width * 0.08)
                    verticalCenter: parent.verticalCenter
                    verticalCenterOffset: root.showSourceFooter ? -Math.round(root.height * 0.04) : 0
                }

                width: Math.round(Math.min(root.width * 0.35, root.height * 0.70))
                height: Math.round(Math.min(root.width * 0.35, root.height * 0.70))
                fillMode: Image.PreserveAspectFit
                smooth: true
                asynchronous: true
                source: Qt.resolvedUrl("./assets/google-weather/" + root.currentGoogleIcon)
            }

            ColumnLayout {
                anchors {
                    left: pillIcon.right
                    leftMargin: Math.round(root.width * 0.04)
                    right: parent.right
                    rightMargin: Math.round(root.width * 0.08)
                    verticalCenter: parent.verticalCenter
                    verticalCenterOffset: root.showSourceFooter ? -Math.round(root.height * 0.04) : 0
                }
                spacing: 0

                Text {
                    text: root.displayTemp(root.weatherData.temp)
                    font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                    font.pixelSize: Math.round(root.height * 0.42)
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 12
                    font.weight: Font.DemiBold
                    color: root.contentTextColor
                    renderType: Text.NativeRendering
                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true
                }

                RowLayout {
                    spacing: Math.max(4, Math.round(root.width * 0.02))
                    visible: root.showHighLow
                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true

                    Text {
                        text: root.displayTemp(root.weatherData.tempMin ?? (root.weatherData.temp ? root.weatherData.temp - 4 : 0))
                        font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                        font.pixelSize: Math.round(root.height * 0.16)
                        fontSizeMode: Text.Fit
                        minimumPixelSize: 9
                        font.weight: Font.Medium
                        color: root.contentTextColor
                        renderType: Text.NativeRendering
                    }

                    Text {
                        text: root.displayTemp(root.weatherData.tempMax ?? (root.weatherData.temp ? root.weatherData.temp + 3 : 0))
                        font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                        font.pixelSize: Math.round(root.height * 0.16)
                        fontSizeMode: Text.Fit
                        minimumPixelSize: 9
                        font.weight: Font.Normal
                        color: Qt.rgba(root.contentTextColor.r, root.contentTextColor.g, root.contentTextColor.b, 0.60)
                        renderType: Text.NativeRendering
                    }
                }
            }

            Text {
                visible: root.showSourceFooter
                anchors {
                    horizontalCenter: parent.horizontalCenter
                    bottom: parent.bottom
                    bottomMargin: Math.round(root.height * 0.05)
                }
                text: "Source: open-meteo.com"
                font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                font.pixelSize: Math.max(8, Math.round(root.height * 0.08))
                fontSizeMode: Text.Fit
                minimumPixelSize: 7
                font.italic: true
                color: Qt.rgba(root.contentTextColor.r, root.contentTextColor.g, root.contentTextColor.b, 0.45)
                renderType: Text.NativeRendering
            }
        }

        // ── Shape 3: Horizontal Pill + Animated Material Cookie Badge ──
        Item {
            anchors.fill: parent
            visible: root.shapeMode === 3

            Item {
                id: cookieBadge
                anchors {
                    right: parent.right
                    rightMargin: Math.round(root.width * 0.06)
                    verticalCenter: parent.verticalCenter
                }
                width: Math.round(Math.min(root.width * 0.35, root.height * 0.80))
                height: width

                // Opacity & Entrance Scale Transition
                opacity: root.cookieOpacity
                scale: root.visible && root.shapeMode === 3 ? 1.0 : 0.85

                Behavior on opacity {
                    NumberAnimation { duration: 400; easing.type: Easing.InOutQuad }
                }
                Behavior on scale {
                    NumberAnimation { duration: 400; easing.type: Easing.OutBack }
                }

                MaterialShape {
                    id: cookieShapeItem
                    anchors.fill: parent
                    shape: "cookie_12"
                    color: root.accentColor
                    borderWidth: 0
                    borderColor: "transparent"

                    // Configurable Smooth Rotation Speed
                    RotationAnimation on rotation {
                        from: 0
                        to: 360
                        duration: Math.max(1000, root.cookieRotateSpeed * 1000)
                        loops: Animation.Infinite
                        running: root.visible && root.shapeMode === 3 && root.cookieRotation
                    }

                    // Soft Opacity Pulse Breathing Animation
                    SequentialAnimation on opacity {
                        running: root.visible && root.shapeMode === 3 && root.cookieRotation
                        loops: Animation.Infinite

                        NumberAnimation {
                            from: 1.0
                            to: 0.82
                            duration: 3500
                            easing.type: Easing.InOutSine
                        }
                        NumberAnimation {
                            from: 0.82
                            to: 1.0
                            duration: 3500
                            easing.type: Easing.InOutSine
                        }
                    }
                }

                ColumnLayout {
                    anchors.centerIn: parent
                    width: parent.width * 0.85
                    spacing: 2

                    Image {
                        Layout.alignment: Qt.AlignHCenter
                        width: Math.round(cookieBadge.height * 0.34)
                        height: Math.round(cookieBadge.height * 0.34)
                        sourceSize.width: Math.round(cookieBadge.height * 0.34)
                        sourceSize.height: Math.round(cookieBadge.height * 0.34)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        asynchronous: true
                        source: Qt.resolvedUrl("./assets/google-weather/" + root.currentGoogleIcon)
                    }

                    Text {
                        Layout.alignment: Qt.AlignHCenter
                        text: root.displayTemp(root.weatherData.temp)
                        font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                        font.pixelSize: Math.round(cookieBadge.height * 0.22)
                        fontSizeMode: Text.Fit
                        minimumPixelSize: 10
                        font.weight: Font.Normal
                        color: "#ffffff"
                        renderType: Text.NativeRendering
                    }
                }
            }

            Rectangle {
                id: dividerLine
                anchors {
                    right: cookieBadge.left
                    rightMargin: Math.round(root.width * 0.03)
                    verticalCenter: parent.verticalCenter
                }
                width: 2
                height: Math.round(root.height * 0.45)
                radius: 1
                color: Qt.rgba(root.contentTextColor.r, root.contentTextColor.g, root.contentTextColor.b, 0.25)
            }

            ColumnLayout {
                anchors {
                    left: parent.left
                    leftMargin: Math.round(root.width * 0.08)
                    right: dividerLine.left
                    rightMargin: Math.round(root.width * 0.03)
                    verticalCenter: parent.verticalCenter
                }
                spacing: Math.round(root.height * 0.04)

                Text {
                    visible: root.showHighLow
                    text: "Today " + root.displayTemp(root.weatherData.tempMin ?? (root.weatherData.temp ? root.weatherData.temp - 4 : 0)) + " / " + root.displayTemp(root.weatherData.tempMax ?? (root.weatherData.temp ? root.weatherData.temp + 3 : 0))
                    font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                    font.pixelSize: Math.round(root.height * 0.15)
                    fontSizeMode: Text.Fit
                    minimumPixelSize: 9
                    font.weight: Font.Normal
                    color: root.contentTextColor
                    renderType: Text.NativeRendering
                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true
                }

                RowLayout {
                    visible: root.showConditionText
                    spacing: 6
                    Layout.alignment: Qt.AlignLeft
                    Layout.fillWidth: true

                    Image {
                        width: Math.round(root.height * 0.16)
                        height: Math.round(root.height * 0.16)
                        Layout.preferredWidth: Math.round(root.height * 0.16)
                        Layout.preferredHeight: Math.round(root.height * 0.16)
                        sourceSize.width: Math.round(root.height * 0.16)
                        sourceSize.height: Math.round(root.height * 0.16)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        asynchronous: true
                        Layout.alignment: Qt.AlignVCenter
                        source: Qt.resolvedUrl("./assets/google-weather/" + root.currentGoogleIcon)
                    }

                    Text {
                        text: (WeatherService.getWeatherCondition ? WeatherService.getWeatherCondition(root.weatherData.wCode ?? 0) : "Clear") || "Clear"
                        font.family: "Google Sans, Product Sans, Inter, Roboto, sans-serif"
                        font.pixelSize: Math.round(root.height * 0.14)
                        fontSizeMode: Text.Fit
                        minimumPixelSize: 8
                        font.weight: Font.Normal
                        color: Qt.rgba(root.contentTextColor.r, root.contentTextColor.g, root.contentTextColor.b, 0.85)
                        renderType: Text.NativeRendering
                        elide: Text.ElideRight
                        Layout.alignment: Qt.AlignVCenter
                        Layout.fillWidth: true
                    }
                }
            }
        }

        // "No Weather Data" Fallback Display
        Column {
            anchors.centerIn: parent
            spacing: Theme.spacingS
            visible: !root.available

            DIcon {
                name: "cloud_off"
                size: Math.round(Math.min(root.width, root.height) * 0.25)
                color: Theme.surfaceVariantText
                anchors.horizontalCenter: parent.horizontalCenter
            }

            StyledText {
                text: I18n.tr("No Weather Data")
                font.pixelSize: Math.max(10, Math.round(Math.min(root.width, root.height) * 0.10))
                color: Theme.surfaceVariantText
                anchors.horizontalCenter: parent.horizontalCenter
            }
        }
    }
}
