import QtQuick
import "../dashboard/cards"

// The dashboard's weather card on the glass
WeatherCard {
    readonly property int pad: 0

    implicitWidth: 300
    color: "transparent"
    highlight: false
    animateIn: false
}
