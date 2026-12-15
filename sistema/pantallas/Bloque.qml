// Bloque "pegatina" ROCK: cara de color con borde grueso y sombra dura gris acero (sin desenfoque).
import QtQuick

Item {
    id: bloque
    property real escala: 1
    property color cara: Rock.isla
    property color borde: Rock.contorno
    property real grosor: 3
    property real radio: 10 * escala
    property real desfase: 4 * escala
    property bool hundido: false
    default property alias contenido: frente.data
    Rectangle {
        x: bloque.desfase; y: bloque.desfase
        width: parent.width; height: parent.height
        radius: bloque.radio
        color: Rock.sombra
    }
    Rectangle {
        id: frente
        x: bloque.hundido ? bloque.desfase / 2 : 0
        y: x
        width: parent.width; height: parent.height
        radius: bloque.radio
        color: bloque.cara
        border.color: bloque.borde
        border.width: bloque.grosor
    }
}
