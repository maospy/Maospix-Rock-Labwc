// Botón "pegatina" ROCK del panel de pantallas: se hunde al pulsarlo; el activo va en color de acento.
import QtQuick

Item {
    id: boton
    property string texto: ""
    property real ancho: 100
    property bool activo: false
    property bool marcado: false      // con estrella (p. ej. la resolución recomendada)
    signal pulsado()
    width: ancho
    height: 36

    Bloque {
        anchors.fill: parent
        radio: 6
        desfase: 3
        grosor: 2
        hundido: zona.pressed
        cara: boton.activo ? Rock.acento : (zona.containsMouse ? Rock.fondo : Rock.isla)
        Text {
            anchors.centerIn: parent
            width: parent.width - 12
            horizontalAlignment: Text.AlignHCenter
            elide: Text.ElideRight
            text: (boton.marcado ? "★ " : "") + boton.texto
            color: boton.activo ? Rock.sobreAcento : Rock.texto
            font { family: Rock.fuente; pixelSize: 13; bold: true }
        }
    }
    MouseArea {
        id: zona
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: boton.pulsado()
    }
}
