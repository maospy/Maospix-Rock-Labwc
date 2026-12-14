// Pantalla de acceso de MAOSPIX-ROCK-LABWC (tema de SDDM, Qt 6).
// Estilo neo brutalista ROCK, como la barra y el dock: bloques planos con borde grueso
// y sombra dura gris acero (sin desenfoque). Solo usa QtQuick.
import QtQuick

Rectangle {
    id: raiz
    width: 1920
    height: 1080
    color: fondo

    // ---- Ajustes (theme.conf) ----
    readonly property color fondo: config.fondo || "#0a0c18"
    readonly property color isla: config.isla || "#161b2e"
    readonly property color contorno: config.contorno || "#05060c"
    readonly property color texto: config.texto || "#eef2fb"
    readonly property color tenue: config.tenue || "#7d869f"
    readonly property color acento: config.acento || "#22e8ff"
    readonly property color amarillo: config.amarillo || "#ffe14d"
    readonly property color rojo: config.rojo || "#ff2d55"
    readonly property color granate: config.granate || "#9e1b32"
    readonly property color sombra: config.sombra || "#7d869f"
    readonly property string fuente: config.fuente || "Chakra Petch"
    readonly property real escala: Math.max(0.75, Math.min(width / 1920, height / 1080) * 1.15)

    // Bloque "pegatina": cara de color con borde grueso y sombra dura desplazada abajo a la derecha
    component Bloque: Item {
        id: bloque
        property color cara: raiz.isla
        property color borde: raiz.contorno
        property real grosor: 3
        property real radio: 10 * raiz.escala
        property real desfase: 4 * raiz.escala
        property bool hundido: false      // al pasar el ratón: se hunde sobre su sombra
        default property alias contenido: frente.data
        Rectangle {
            x: bloque.desfase; y: bloque.desfase
            width: parent.width; height: parent.height
            radius: bloque.radio
            color: raiz.sombra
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

    // ---- Usuarios y sesiones (se leen de los modelos de SDDM) ----
    property int usuarioActual: Math.max(0, userModel.lastIndex)
    property int sesionActual: 0
    property bool ocupado: false

    Repeater {
        id: usuarios
        model: userModel
        delegate: Item {
            required property string name
            required property string realName
            visible: false
            property string nombre: name
            property string nombreReal: realName
        }
    }
    Repeater {
        id: sesiones
        model: sessionModel
        delegate: Item {
            required property string name
            visible: false
            property string nombre: name
        }
    }

    function nombreUsuario() {
        if (usuarios.count === 0) return userModel.lastUser || ""
        var u = usuarios.itemAt(usuarioActual)
        return u ? u.nombre : (userModel.lastUser || "")
    }
    function nombreVisible() {
        if (usuarios.count === 0) return userModel.lastUser || ""
        var u = usuarios.itemAt(usuarioActual)
        if (!u) return userModel.lastUser || ""
        return u.nombreReal !== "" ? u.nombreReal : u.nombre
    }
    function nombreSesion() {
        if (sesiones.count === 0) return ""
        var s = sesiones.itemAt(sesionActual)
        return s ? s.nombre : ""
    }
    // La primera vez (o si la última fue "labwc" a secas) se elige la sesión MAOSPIX-ROCK,
    // que es la completa de MaosPix (teclado, variables de entorno, ajustes para VirtualBox).
    function elegirSesion() {
        var pref = (config.sesionPreferida || "maospix").toLowerCase()
        var ultima = Math.max(0, sessionModel.lastIndex)
        var s = sesiones.itemAt(ultima)
        var nombre = s ? s.nombre.toLowerCase() : ""
        if (nombre.indexOf("labwc") === -1 || nombre.indexOf(pref) !== -1) {
            sesionActual = ultima
            return
        }
        for (var i = 0; i < sesiones.count; i++) {
            if (sesiones.itemAt(i) && sesiones.itemAt(i).nombre.toLowerCase().indexOf(pref) !== -1) {
                sesionActual = i
                return
            }
        }
        sesionActual = ultima
    }
    function entrar() {
        if (ocupado) return
        ocupado = true
        mensaje.text = ""
        sddm.login(nombreUsuario(), clave.text, sesionActual)
    }

    Connections {
        target: sddm
        function onLoginFailed() {
            raiz.ocupado = false
            clave.text = ""
            mensaje.color = raiz.rojo
            mensaje.text = "Contraseña incorrecta"
            sacudida.start()
            clave.forceActiveFocus()
        }
        function onLoginSucceeded() {
            mensaje.color = raiz.acento
            mensaje.text = "Entrando…"
        }
        function onInformationMessage(message) {
            mensaje.color = raiz.rojo
            mensaje.text = message
        }
    }

    // ---- Fondo ----
    Image {
        anchors.fill: parent
        source: config.background || "fondo.jpg"
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
    }
    Rectangle {   // velo oscuro parejo para que la tarjeta resalte
        anchors.fill: parent
        color: "#5905060c"
    }

    // ---- Reloj: letra gruesa con sombra dura, como el nombre del fondo ----
    Column {
        id: reloj
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.09
        spacing: 12 * raiz.escala
        property date ahora: new Date()
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: reloj.ahora = new Date()
        }
        Item {
            anchors.horizontalCenter: parent.horizontalCenter
            width: hora.implicitWidth; height: hora.implicitHeight
            Text {
                x: 7 * raiz.escala; y: x
                text: hora.text; font: hora.font
                color: raiz.granate
            }
            Text {
                id: hora
                text: Qt.formatTime(reloj.ahora, "HH:mm")
                color: raiz.texto
                font.family: raiz.fuente
                font.pixelSize: 112 * raiz.escala
                font.weight: Font.Bold
                font.italic: true
            }
        }
        Bloque {
            anchors.horizontalCenter: parent.horizontalCenter
            width: fecha.implicitWidth + 32 * raiz.escala
            height: 38 * raiz.escala
            cara: raiz.amarillo
            radio: 8 * raiz.escala
            Text {
                id: fecha
                anchors.centerIn: parent
                text: {
                    var t = Qt.locale("es_ES").toString(reloj.ahora, "dddd d 'de' MMMM")
                    return t.charAt(0).toUpperCase() + t.slice(1)
                }
                color: raiz.contorno
                font.family: raiz.fuente
                font.pixelSize: 19 * raiz.escala
                font.weight: Font.Bold
            }
        }
    }

    // ---- Tarjeta de acceso ----
    Bloque {
        id: tarjeta
        width: 430 * raiz.escala
        height: columna.implicitHeight + 60 * raiz.escala
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: reloj.bottom
        anchors.topMargin: parent.height * 0.06
        radio: 14 * raiz.escala
        desfase: 7 * raiz.escala
        grosor: 4

        SequentialAnimation {
            id: sacudida
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 14; duration: 70 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -8; duration: 60 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        Column {
            id: columna
            anchors.centerIn: parent
            width: parent.width - 60 * raiz.escala
            spacing: 16 * raiz.escala

            Bloque {   // logo sobre placa amarilla, como el botón ROCK de la barra
                anchors.horizontalCenter: parent.horizontalCenter
                width: 104 * raiz.escala; height: width
                cara: raiz.amarillo
                radio: 14 * raiz.escala
                desfase: 5 * raiz.escala
                Image {
                    anchors.centerIn: parent
                    source: config.logo || "logo.png"
                    width: parent.width * 0.78; height: width
                    fillMode: Image.PreserveAspectFit
                    smooth: true
                    mipmap: true
                }
            }

            // Usuario (con flechas si hay más de uno)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14 * raiz.escala
                Text {
                    visible: userModel.count > 1
                    text: "‹"
                    color: zonaIzq.containsMouse ? raiz.amarillo : raiz.tenue
                    font.pixelSize: 32 * raiz.escala
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        id: zonaIzq
                        anchors.fill: parent; anchors.margins: -10
                        hoverEnabled: true
                        onClicked: raiz.usuarioActual = (raiz.usuarioActual + userModel.count - 1) % userModel.count
                    }
                }
                Text {
                    text: raiz.nombreVisible().toUpperCase()
                    color: raiz.texto
                    font.family: raiz.fuente
                    font.pixelSize: 26 * raiz.escala
                    font.weight: Font.Bold
                    font.letterSpacing: 1.5
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: userModel.count > 1
                    text: "›"
                    color: zonaDer.containsMouse ? raiz.amarillo : raiz.tenue
                    font.pixelSize: 32 * raiz.escala
                    font.bold: true
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        id: zonaDer
                        anchors.fill: parent; anchors.margins: -10
                        hoverEnabled: true
                        onClicked: raiz.usuarioActual = (raiz.usuarioActual + 1) % userModel.count
                    }
                }
            }

            // Contraseña + botón entrar
            Row {
                width: parent.width
                spacing: 12 * raiz.escala
                Rectangle {
                    width: parent.width - botonEntrar.width - parent.spacing
                    height: 50 * raiz.escala
                    radius: 9 * raiz.escala
                    color: raiz.fondo
                    border.color: clave.activeFocus ? raiz.acento : raiz.tenue
                    border.width: 3
                    TextInput {
                        id: clave
                        anchors.fill: parent
                        anchors.leftMargin: 16 * raiz.escala
                        anchors.rightMargin: 16 * raiz.escala
                        verticalAlignment: TextInput.AlignVCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        color: raiz.texto
                        selectionColor: raiz.acento
                        font.family: raiz.fuente
                        font.pixelSize: 19 * raiz.escala
                        focus: true
                        clip: true
                        Keys.onReturnPressed: raiz.entrar()
                        Keys.onEnterPressed: raiz.entrar()
                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            visible: clave.text.length === 0
                            text: "Contraseña"
                            color: raiz.tenue
                            font: clave.font
                        }
                    }
                }
                Bloque {
                    id: botonEntrar
                    width: 50 * raiz.escala; height: width
                    cara: raiz.acento
                    radio: 9 * raiz.escala
                    hundido: zonaEntrar.containsMouse
                    Text {
                        anchors.centerIn: parent
                        text: "→"
                        color: raiz.contorno
                        font.pixelSize: 24 * raiz.escala
                        font.bold: true
                    }
                    MouseArea {
                        id: zonaEntrar
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: raiz.entrar()
                    }
                }
            }

            Text {
                id: mensaje
                anchors.horizontalCenter: parent.horizontalCenter
                text: keyboard && keyboard.capsLock ? "Bloq Mayús activado" : ""
                color: raiz.rojo
                font.family: raiz.fuente
                font.pixelSize: 15 * raiz.escala
                font.weight: Font.Bold
                height: 18 * raiz.escala
            }
        }
    }

    // ---- Barra inferior: sesión y energía ----
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 30 * raiz.escala
        height: 42 * raiz.escala

        Bloque {   // sesión (clic para cambiar)
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height
            width: textoSesion.implicitWidth + 34 * raiz.escala
            hundido: zonaSesion.containsMouse
            Text {
                id: textoSesion
                anchors.centerIn: parent
                text: "SESIÓN: " + raiz.nombreSesion() + (sessionModel.count > 1 ? "  ▾" : "")
                color: raiz.texto
                font.family: raiz.fuente
                font.pixelSize: 15 * raiz.escala
                font.weight: Font.Bold
            }
            MouseArea {
                id: zonaSesion
                anchors.fill: parent
                hoverEnabled: true
                onClicked: raiz.sesionActual = (raiz.sesionActual + 1) % Math.max(1, sessionModel.count)
            }
        }

        Row {   // energía: el apagado siempre en rojo, como en la barra
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 14 * raiz.escala
            Repeater {
                model: [
                    { texto: "SUSPENDER", accion: "suspender", ok: sddm.canSuspend, color: raiz.acento },
                    { texto: "REINICIAR", accion: "reiniciar", ok: sddm.canReboot, color: raiz.amarillo },
                    { texto: "APAGAR", accion: "apagar", ok: sddm.canPowerOff, color: raiz.rojo }
                ]
                delegate: Bloque {
                    required property var modelData
                    visible: modelData.ok
                    height: 42 * raiz.escala
                    width: etiqueta.implicitWidth + 30 * raiz.escala
                    cara: modelData.color
                    hundido: zona.containsMouse
                    Text {
                        id: etiqueta
                        anchors.centerIn: parent
                        text: modelData.texto
                        color: raiz.contorno
                        font.family: raiz.fuente
                        font.pixelSize: 15 * raiz.escala
                        font.weight: Font.Bold
                    }
                    MouseArea {
                        id: zona
                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            if (modelData.accion === "suspender") sddm.suspend()
                            else if (modelData.accion === "reiniciar") sddm.reboot()
                            else sddm.powerOff()
                        }
                    }
                }
            }
        }
    }

    Component.onCompleted: {
        elegirSesion()
        clave.forceActiveFocus()
    }
}
