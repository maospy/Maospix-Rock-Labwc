// Panel de pantallas de MAOSPIX-ROCK-LABWC (Quickshell): escala (0.75x, 1x… 2x), resolución y giro;
// con varias pantallas, también posición y encender/apagar.
// Lo abre maospix-pantallas panel (botón de la barra o SUPER + SHIFT + P). Esc o un clic fuera lo cierran.
// Los cambios los aplica y los guarda maospix-pantallas (wlr-randr); al cambiar la resolución, el giro
// o al apagar una pantalla hay 15 s para confirmar: si no, se deshace (por si algo queda en negro).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: raiz
    property var salidas: []              // todas, también las apagadas
    readonly property var encendidas: salidas.filter(function(s) { return s.enabled })
    property bool duplicando: false       // wl-mirror en marcha (maospix-pantallas duplicar)
    property var deshacer: []             // orden para volver atrás si no se confirma el cambio
    readonly property bool pendiente: deshacer.length > 0
    property int cuenta: 0
    // 0.75x: más espacio en pantallas chicas (p. ej. 1366x768): todo se ve más pequeño
    readonly property var escalas: [0.75, 1, 1.25, 1.5, 1.75, 2]
    readonly property var giros: [["normal", "Normal"], ["90", "90°"], ["180", "180°"], ["270", "270°"]]
    readonly property var lados: [["izquierda", "Izquierda"], ["derecha", "Derecha"], ["arriba", "Arriba"], ["abajo", "Abajo"]]

    function leer() { lector.running = true; espejo.running = true }
    function ejecutar(args) {
        accion.command = ["maospix-pantallas"].concat(args)
        accion.running = true
    }
    function textoModo(m) { return m.width + "x" + m.height + "@" + m.refresh.toFixed(3) }
    // Una resolución por tamaño (la de más Hz), de la más grande a la más chica; como mucho 8
    function resoluciones(s) {
        var vistos = {}, lista = []
        for (var i = 0; i < s.modes.length; i++) {
            var m = s.modes[i], k = m.width + "x" + m.height
            if (vistos[k] === undefined || m.refresh > lista[vistos[k]].refresh) {
                if (vistos[k] === undefined) { vistos[k] = lista.length; lista.push(m) }
                else lista[vistos[k]] = m
            }
        }
        lista.sort(function(a, b) { return b.width * b.height - a.width * a.height })
        return lista.slice(0, 8)
    }
    function actual(s) {
        for (var i = 0; i < s.modes.length; i++) if (s.modes[i].current) return s.modes[i]
        return null
    }
    // Cambio que hay que confirmar: se aplica y, si en 15 s no se pulsa Mantener, se deshace
    function conConfirmacion(orden, ordenDeshacer) {
        deshacer = ordenDeshacer
        cuenta = 15
        ejecutar(orden)
    }
    function cambiarModo(s, m) {
        var ant = actual(s)
        if (!ant || (ant.width === m.width && ant.height === m.height)) return
        conConfirmacion(["modo", s.name, textoModo(m)], ["modo", s.name, textoModo(ant)])
    }
    function cambiarGiro(s, g) {
        if ((s.transform || "normal") === g) return
        conConfirmacion(["giro", s.name, g], ["giro", s.name, s.transform || "normal"])
    }
    function apagar(s) { conConfirmacion(["apagar", s.name], ["encender", s.name]) }
    // La otra pantalla encendida (referencia para la posición)
    function otra(s) {
        for (var i = 0; i < encendidas.length; i++) if (encendidas[i].name !== s.name) return encendidas[i]
        return null
    }
    // Tamaño en el escritorio: el modo dividido por la escala, y girado si va a 90° o 270°
    function tam(s) {
        var m = actual(s) || { width: 0, height: 0 }
        var w = m.width / (s.scale || 1), h = m.height / (s.scale || 1)
        var t = s.transform || "normal"
        return (t.indexOf("90") >= 0 || t.indexOf("270") >= 0) ? [h, w] : [w, h]
    }
    function lado(s, o) {
        if (!o || !s.position || !o.position) return ""
        var a = tam(s), b = tam(o)
        if (s.position.x + a[0] <= o.position.x) return "izquierda"
        if (s.position.x >= o.position.x + b[0]) return "derecha"
        if (s.position.y + a[1] <= o.position.y) return "arriba"
        if (s.position.y >= o.position.y + b[1]) return "abajo"
        return ""
    }
    function mantener() { deshacer = []; reloj.stop() }
    function volver() {
        if (pendiente) ejecutar(deshacer)
        deshacer = []; reloj.stop()
    }

    Process {
        id: lector
        command: ["wlr-randr", "--json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    raiz.salidas = JSON.parse(this.text)
                } catch (e) { raiz.salidas = [] }
            }
        }
    }
    Process {
        id: espejo
        command: ["pgrep", "-x", "wl-mirror"]
        running: true
        onExited: function(codigo) { raiz.duplicando = codigo === 0 }
    }
    Process {
        id: accion
        onExited: {
            raiz.leer()
            if (raiz.pendiente) reloj.restart()
        }
    }
    Timer {
        id: reloj
        interval: 1000; repeat: true
        onTriggered: { raiz.cuenta -= 1; if (raiz.cuenta <= 0) raiz.volver() }
    }

    PanelWindow {
        id: ventana
        screen: Quickshell.screens[0]
        anchors { top: true; bottom: true; left: true; right: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
        WlrLayershell.namespace: "maospix-pantallas"

        // Clic fuera de la tarjeta: cerrar (si hay una resolución sin confirmar, se vuelve atrás)
        MouseArea {
            anchors.fill: parent
            onClicked: { raiz.volver(); Qt.quit() }
        }
        Item {
            anchors.fill: parent
            focus: true
            Keys.onEscapePressed: { raiz.volver(); Qt.quit() }
        }

        Bloque {
            id: tarjeta
            anchors { top: parent.top; right: parent.right; topMargin: 58; rightMargin: 18 }
            width: 430
            height: columna.implicitHeight + 36
            MouseArea { anchors.fill: parent }   // los clics dentro no cierran el panel

            Column {
                id: columna
                x: 18; y: 18
                width: parent.width - 36
                spacing: 12

                Text {
                    text: "PANTALLAS"
                    color: Rock.acento
                    font { family: Rock.fuente; pixelSize: 20; bold: true; italic: true }
                }

                Repeater {
                    model: raiz.salidas
                    delegate: Column {
                        id: bloqueSalida
                        required property var modelData
                        width: columna.width
                        spacing: 8

                        readonly property bool encendida: modelData.enabled === true
                        readonly property var otraSalida: raiz.otra(modelData)

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: (bloqueSalida.modelData.make ? bloqueSalida.modelData.make + " " : "")
                                  + (bloqueSalida.modelData.model || "") + "  ·  " + bloqueSalida.modelData.name
                                  + (bloqueSalida.encendida ? "" : "  ·  APAGADA")
                            color: bloqueSalida.encendida ? Rock.texto : Rock.tenue
                            font { family: Rock.fuente; pixelSize: 14; bold: true }
                        }
                        Boton {
                            visible: !bloqueSalida.encendida
                            texto: "Encender esta pantalla"
                            ancho: parent.width
                            onPulsado: raiz.ejecutar(["encender", bloqueSalida.modelData.name])
                        }

                        Text {
                            visible: bloqueSalida.encendida
                            text: "ESCALA"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Row {
                            visible: bloqueSalida.encendida
                            spacing: 8
                            Repeater {
                                model: raiz.escalas
                                delegate: Boton {
                                    required property var modelData
                                    texto: modelData + "x"
                                    ancho: 59
                                    activo: Math.abs((bloqueSalida.modelData.scale || 1) - modelData) < 0.01
                                    onPulsado: raiz.ejecutar(["escala", bloqueSalida.modelData.name, String(modelData)])
                                }
                            }
                        }

                        Text {
                            visible: bloqueSalida.encendida
                            text: "RESOLUCIÓN"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Flow {
                            visible: bloqueSalida.encendida
                            width: parent.width
                            spacing: 8
                            Repeater {
                                model: raiz.resoluciones(bloqueSalida.modelData)
                                delegate: Boton {
                                    required property var modelData
                                    texto: modelData.width + "×" + modelData.height
                                    ancho: 120
                                    activo: modelData.current === true
                                    marcado: modelData.preferred === true
                                    onPulsado: raiz.cambiarModo(bloqueSalida.modelData, modelData)
                                }
                            }
                        }

                        Text {
                            visible: bloqueSalida.encendida
                            text: "GIRO"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Row {
                            visible: bloqueSalida.encendida
                            spacing: 8
                            Repeater {
                                model: raiz.giros
                                delegate: Boton {
                                    required property var modelData
                                    texto: modelData[1]
                                    ancho: 92
                                    activo: (bloqueSalida.modelData.transform || "normal") === modelData[0]
                                    onPulsado: raiz.cambiarGiro(bloqueSalida.modelData, modelData[0])
                                }
                            }
                        }

                        // Con más de una pantalla encendida: dónde va esta respecto de la otra
                        Text {
                            visible: bloqueSalida.encendida && bloqueSalida.otraSalida !== null
                            width: parent.width
                            elide: Text.ElideRight
                            text: "POSICIÓN (respecto de " + (bloqueSalida.otraSalida ? bloqueSalida.otraSalida.name : "") + ")"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Row {
                            visible: bloqueSalida.encendida && bloqueSalida.otraSalida !== null
                            spacing: 8
                            Repeater {
                                model: raiz.lados
                                delegate: Boton {
                                    required property var modelData
                                    texto: modelData[1]
                                    ancho: 92
                                    activo: raiz.lado(bloqueSalida.modelData, bloqueSalida.otraSalida) === modelData[0]
                                    onPulsado: raiz.ejecutar(["posicion", bloqueSalida.modelData.name,
                                                              modelData[0], bloqueSalida.otraSalida.name])
                                }
                            }
                        }
                        Boton {
                            visible: bloqueSalida.encendida && raiz.encendidas.length > 1
                            texto: "Apagar esta pantalla"
                            ancho: parent.width
                            onPulsado: raiz.apagar(bloqueSalida.modelData)
                        }
                    }
                }

                // Confirmación tras cambiar la resolución
                Bloque {
                    visible: raiz.pendiente
                    width: columna.width
                    height: 92
                    cara: Rock.amarillo
                    Column {
                        x: 14; y: 10
                        spacing: 8
                        Text {
                            text: "¿Se ve bien? Vuelve atrás en " + raiz.cuenta + " s"
                            color: Rock.sobreAmarillo
                            font { family: Rock.fuente; pixelSize: 14; bold: true }
                        }
                        Row {
                            spacing: 8
                            Boton { texto: "Mantener"; ancho: 120; activo: true; onPulsado: raiz.mantener() }
                            Boton { texto: "Volver"; ancho: 120; onPulsado: raiz.volver() }
                        }
                    }
                }

                // Con dos pantallas: extendida (lo normal) o duplicada (espejo con wl-mirror)
                Boton {
                    visible: raiz.encendidas.length > 1 || raiz.duplicando
                    texto: raiz.duplicando ? "Dejar de duplicar (volver a extendida)" : "Duplicar pantalla (espejo)"
                    activo: raiz.duplicando
                    ancho: columna.width
                    onPulsado: { raiz.mantener(); raiz.ejecutar(["duplicar"]) }
                }
                Boton {
                    texto: "Acomodar pantallas arrastrándolas (wdisplays)…"
                    ancho: columna.width
                    onPulsado: { raiz.mantener(); raiz.ejecutar(["avanzado"]) }
                }
                Text {
                    text: "★ resolución recomendada por la pantalla  ·  Esc: cerrar"
                    color: Rock.tenue
                    font { family: Rock.fuente; pixelSize: 11 }
                }
            }
        }
    }
}
