// Pantalla de acceso de MAOSPIX-ROCK-LABWC (tema de SDDM, Qt 6).
// Solo usa QtQuick: fondo neón, reloj grande y una tarjeta plana con borde cian
// (estilo del dock y la barra de Noctalia en MaosPix).
import QtQuick

Rectangle {
    id: raiz
    width: 1920
    height: 1080
    color: "#0f1524"

    // ---- Ajustes (theme.conf) ----
    readonly property color acento: config.acento || "#4fd8e8"
    readonly property color violeta: config.violeta || "#ff2d95"
    readonly property color fondoTarjeta: config.fondoTarjeta || "#d90f1524"
    readonly property color texto: config.texto || "#e6ecff"
    readonly property color textoSuave: config.textoSuave || "#88a8d8"
    readonly property color colorError: config.error || "#f2878f"
    readonly property string fuente: config.fuente || "Noto Sans"
    readonly property real escala: Math.max(0.75, Math.min(width / 1920, height / 1080) * 1.15)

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
    // La primera vez (o si la última fue "Hyprland" a secas) se elige Hyprland con uwsm,
    // que es la sesión completa de MaosPix (variables de entorno, servicios de usuario).
    function elegirSesion() {
        var pref = (config.sesionPreferida || "uwsm").toLowerCase()
        var ultima = Math.max(0, sessionModel.lastIndex)
        var s = sesiones.itemAt(ultima)
        var nombre = s ? s.nombre.toLowerCase() : ""
        if (nombre.indexOf("hyprland") === -1 || nombre.indexOf(pref) !== -1) {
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
            mensaje.color = raiz.colorError
            mensaje.text = "Contraseña incorrecta"
            sacudida.start()
            clave.forceActiveFocus()
        }
        function onLoginSucceeded() {
            mensaje.color = raiz.acento
            mensaje.text = "Entrando…"
        }
        function onInformationMessage(message) {
            mensaje.color = raiz.colorError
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
    Rectangle {   // velo oscuro para que se lea el texto
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#990f1524" }
            GradientStop { position: 0.55; color: "#660f1524" }
            GradientStop { position: 1.0; color: "#cc0f1524" }
        }
    }

    // ---- Reloj ----
    Column {
        id: reloj
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: parent.top
        anchors.topMargin: parent.height * 0.12
        spacing: 4 * raiz.escala
        property date ahora: new Date()
        Timer {
            interval: 1000; running: true; repeat: true
            onTriggered: reloj.ahora = new Date()
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: Qt.formatTime(reloj.ahora, "HH:mm")
            color: raiz.texto
            font.family: raiz.fuente
            font.pixelSize: 96 * raiz.escala
            font.weight: Font.Light
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            text: {
                var t = Qt.locale("es_ES").toString(reloj.ahora, "dddd d 'de' MMMM")
                return t.charAt(0).toUpperCase() + t.slice(1)
            }
            color: raiz.acento
            font.family: raiz.fuente
            font.pixelSize: 22 * raiz.escala
        }
    }

    // ---- Tarjeta de acceso ----
    Rectangle {
        id: tarjeta
        width: 420 * raiz.escala
        height: columna.implicitHeight + 56 * raiz.escala
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.top: reloj.bottom
        anchors.topMargin: parent.height * 0.07
        color: raiz.fondoTarjeta
        border.color: raiz.acento
        border.width: 2
        radius: 0

        SequentialAnimation {
            id: sacudida
            property real x0: 0
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -14; duration: 50 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 14; duration: 70 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: -8; duration: 60 }
            NumberAnimation { target: tarjeta; property: "anchors.horizontalCenterOffset"; to: 0; duration: 50 }
        }

        Column {
            id: columna
            anchors.centerIn: parent
            width: parent.width - 56 * raiz.escala
            spacing: 16 * raiz.escala

            Image {
                anchors.horizontalCenter: parent.horizontalCenter
                source: config.logo || "logo.png"
                width: 96 * raiz.escala
                height: width
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }

            // Usuario (con flechas si hay más de uno)
            Row {
                anchors.horizontalCenter: parent.horizontalCenter
                spacing: 14 * raiz.escala
                Text {
                    visible: userModel.count > 1
                    text: "‹"
                    color: zonaIzq.containsMouse ? raiz.acento : raiz.textoSuave
                    font.pixelSize: 30 * raiz.escala
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        id: zonaIzq
                        anchors.fill: parent; anchors.margins: -10
                        hoverEnabled: true
                        onClicked: raiz.usuarioActual = (raiz.usuarioActual + userModel.count - 1) % userModel.count
                    }
                }
                Text {
                    text: raiz.nombreVisible()
                    color: raiz.texto
                    font.family: raiz.fuente
                    font.pixelSize: 24 * raiz.escala
                    font.weight: Font.DemiBold
                    anchors.verticalCenter: parent.verticalCenter
                }
                Text {
                    visible: userModel.count > 1
                    text: "›"
                    color: zonaDer.containsMouse ? raiz.acento : raiz.textoSuave
                    font.pixelSize: 30 * raiz.escala
                    anchors.verticalCenter: parent.verticalCenter
                    MouseArea {
                        id: zonaDer
                        anchors.fill: parent; anchors.margins: -10
                        hoverEnabled: true
                        onClicked: raiz.usuarioActual = (raiz.usuarioActual + 1) % userModel.count
                    }
                }
            }

            // Contraseña
            Rectangle {
                width: parent.width
                height: 48 * raiz.escala
                color: "#80151d33"
                border.color: clave.activeFocus ? raiz.acento : "#3b4a6b"
                border.width: 2
                radius: 0
                TextInput {
                    id: clave
                    anchors.fill: parent
                    anchors.leftMargin: 14 * raiz.escala
                    anchors.rightMargin: 52 * raiz.escala
                    verticalAlignment: TextInput.AlignVCenter
                    echoMode: TextInput.Password
                    passwordCharacter: "●"
                    color: raiz.texto
                    selectionColor: raiz.acento
                    font.family: raiz.fuente
                    font.pixelSize: 18 * raiz.escala
                    focus: true
                    clip: true
                    Keys.onReturnPressed: raiz.entrar()
                    Keys.onEnterPressed: raiz.entrar()
                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        visible: clave.text.length === 0
                        text: "Contraseña"
                        color: raiz.textoSuave
                        font: clave.font
                    }
                }
                Rectangle {   // botón entrar
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.bottom: parent.bottom
                    anchors.margins: 6 * raiz.escala
                    width: height
                    color: zonaEntrar.containsMouse ? raiz.acento : "transparent"
                    border.color: raiz.acento
                    border.width: 1
                    Text {
                        anchors.centerIn: parent
                        text: "→"
                        color: zonaEntrar.containsMouse ? "#0f1524" : raiz.acento
                        font.pixelSize: 20 * raiz.escala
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
                color: raiz.colorError
                font.family: raiz.fuente
                font.pixelSize: 14 * raiz.escala
                height: 18 * raiz.escala
            }
        }
    }

    // ---- Barra inferior: sesión y energía ----
    Item {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 28 * raiz.escala
        height: 40 * raiz.escala

        Rectangle {   // sesión (clic para cambiar)
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
            height: parent.height
            width: textoSesion.implicitWidth + 32 * raiz.escala
            color: zonaSesion.containsMouse ? "#332a3a5a" : raiz.fondoTarjeta
            border.color: raiz.violeta
            border.width: 1
            Text {
                id: textoSesion
                anchors.centerIn: parent
                text: "Sesión: " + raiz.nombreSesion() + (sessionModel.count > 1 ? "  ▾" : "")
                color: raiz.texto
                font.family: raiz.fuente
                font.pixelSize: 15 * raiz.escala
            }
            MouseArea {
                id: zonaSesion
                anchors.fill: parent
                hoverEnabled: true
                onClicked: raiz.sesionActual = (raiz.sesionActual + 1) % Math.max(1, sessionModel.count)
            }
        }

        Row {   // energía
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: 10 * raiz.escala
            Repeater {
                model: [
                    { texto: "Suspender", accion: "suspender", ok: sddm.canSuspend },
                    { texto: "Reiniciar", accion: "reiniciar", ok: sddm.canReboot },
                    { texto: "Apagar", accion: "apagar", ok: sddm.canPowerOff }
                ]
                delegate: Rectangle {
                    required property var modelData
                    visible: modelData.ok
                    height: 40 * raiz.escala
                    width: etiqueta.implicitWidth + 28 * raiz.escala
                    color: zona.containsMouse ? raiz.acento : raiz.fondoTarjeta
                    border.color: raiz.acento
                    border.width: 1
                    Text {
                        id: etiqueta
                        anchors.centerIn: parent
                        text: modelData.texto
                        color: zona.containsMouse ? "#0f1524" : raiz.texto
                        font.family: raiz.fuente
                        font.pixelSize: 15 * raiz.escala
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
