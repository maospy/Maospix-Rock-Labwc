// Lo que se ve en cada monitor bloqueado: el mismo diseño que la pantalla de acceso (SDDM).
import QtQuick

Rectangle {
    id: pantalla
    required property var ctl        // el ShellRoot de shell.qml: clave, estado, intentar()
    color: Rock.fondo
    readonly property real escala: Math.max(0.75, Math.min(width / 1920, height / 1080) * 1.15)

    // ---- Fondo: el fondo de pantalla elegido, con un velo oscuro ----
    Image {
        anchors.fill: parent
        source: Rock.fondoImagen !== "" ? "file://" + Rock.fondoImagen : ""
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
    }
    Rectangle { anchors.fill: parent; color: "#7305060c" }

    // ---- Reloj ----
    Column {
        id: reloj
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.09
        spacing: 12 * pantalla.escala
        property date ahora: new Date()
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: reloj.ahora = new Date()
        }
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: hora.implicitWidth; height: hora.implicitHeight
            Text {
                x: 7 * pantalla.escala; y: x
                text: hora.text; font: hora.font
                color: Rock.granate
            }
            Text {
                id: hora
                text: Qt.formatTime(reloj.ahora, "HH:mm")
                color: Rock.texto
                font.family: Rock.fuente
                font.pixelSize: 112 * pantalla.escala
                font.weight: Font.Bold
                font.italic: true
            }
        }
        Bloque {
            anchors.horizontalCenter: parent.horizontalCenter
            escala: pantalla.escala
            width: fecha.implicitWidth + 32 * pantalla.escala
            height: 38 * pantalla.escala
            cara: Rock.amarillo
            radio: 8 * pantalla.escala
            Text {
                id: fecha
                anchors.centerIn: parent
                text: {
                    var t = Qt.locale("es_ES").toString(reloj.ahora, "dddd d 'de' MMMM")
                    return t.charAt(0).toUpperCase() + t.slice(1)
                }
                color: Rock.sobreAmarillo
                font.family: Rock.fuente
                font.pixelSize: 19 * pantalla.escala
                font.weight: Font.Bold
            }
        }
    }

    // ---- Tarjeta ----
    Bloque {
        id: tarjeta
        escala: pantalla.escala
        width: 430 * pantalla.escala
        height: columna.implicitHeight + 60 * pantalla.escala
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: reloj.bottom
        anchors.topMargin: parent.height * 0.06
        radio: 14 * pantalla.escala
        desfase: 7 * pantalla.escala
        grosor: 4

        SequentialAnimation {
            id: sacudida
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 14; duration: 70 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -8; duration: 60 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }
        Connections {
            target: pantalla.ctl
            function onFallo() { sacudida.start() }
        }

        Column {
            id: columna
            anchors.centerIn: parent
            width: parent.width - 60 * pantalla.escala
            spacing: 16 * pantalla.escala

            Bloque {   // logo sobre placa amarilla, como el botón ROCK de la barra
                anchors.horizontalCenter: parent.horizontalCenter
                escala: pantalla.escala
                width: 104 * pantalla.escala; height: width
                cara: Rock.amarillo
                radio: 14 * pantalla.escala
                desfase: 5 * pantalla.escala
                Image {
                    anchors.centerIn: parent
                    source: "file://" + Rock.logo
                    width: parent.width * 0.78; height: width
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: Rock.usuario.toUpperCase()
                color: Rock.texto
                font.family: Rock.fuente
                font.pixelSize: 26 * pantalla.escala
                font.weight: Font.Bold
                font.letterSpacing: 1.5
            }

            // Contraseña + botón
            Row {
                width: parent.width
                spacing: 12 * pantalla.escala
                Rectangle {
                    width: parent.width - botonEntrar.width - parent.spacing
                    height: 50 * pantalla.escala
                    radius: 9 * pantalla.escala
                    color: Rock.fondo
                    border.color: pantalla.ctl.estado === "error" ? Rock.rojo
                                : clave.activeFocus ? Rock.acento : Rock.tenue
                    border.width: 3
                    TextInput {
                        id: clave
                        anchors.fill: parent
                        anchors.leftMargin: 16 * pantalla.escala
                        anchors.rightMargin: 16 * pantalla.escala
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: Rock.texto
                        selectionColor: Rock.acento
                        font.family: Rock.fuente
                        font.pixelSize: 19 * pantalla.escala
                        focus: true
                        clip: true
                        readOnly: pantalla.ctl.estado === "comprobando"
                        // la misma clave en todos los monitores
                        text: pantalla.ctl.clave
                        onTextEdited: { pantalla.ctl.clave = text; pantalla.ctl.estado = "" }
                        Keys.onReturnPressed: pantalla.ctl.intentar()
                        Keys.onEnterPressed: pantalla.ctl.intentar()
                        Keys.onEscapePressed: pantalla.ctl.clave = ""
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: clave.text.length === 0
                            text: "Contraseña"
                            color: Rock.tenue
                            font: clave.font
                        }
                    }
                }
                Bloque {
                    id: botonEntrar
                    escala: pantalla.escala
                    width: 50 * pantalla.escala; height: width
                    cara: Rock.acento
                    radio: 9 * pantalla.escala
                    hundido: zonaEntrar.containsMouse
                    Text {
                        anchors.centerIn: parent
                        text: pantalla.ctl.estado === "comprobando" ? "…" : "→"
                        color: Rock.sobreAcento
                        font.pixelSize: 24 * pantalla.escala
                        font.bold: true
                    }
                    MouseArea {
                        id: zonaEntrar
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: pantalla.ctl.intentar()
                    }
                }
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: pantalla.ctl.mensaje
                color: pantalla.ctl.estado === "error" ? Rock.rojo : Rock.tenue
                font.family: Rock.fuente
                font.pixelSize: 15 * pantalla.escala
                font.weight: Font.Bold
                height: 18 * pantalla.escala
            }
        }
    }

    // ---- Aviso abajo a la izquierda, como la sesión en la pantalla de acceso ----
    Bloque {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 30 * pantalla.escala
        escala: pantalla.escala
        height: 42 * pantalla.escala
        width: aviso.implicitWidth + 34 * pantalla.escala
        Text {
            id: aviso
            anchors.centerIn: parent
            text: "🔒  PANTALLA BLOQUEADA"
            color: Rock.texto
            font.family: Rock.fuente
            font.pixelSize: 15 * pantalla.escala
            font.weight: Font.Bold
        }
    }

    Component.onCompleted: clave.forceActiveFocus()
}
