// Panel de pantallas de MAOSPIX-ROCK-LABWC (Quickshell): escala (1x, 1.25x… 2x) y resolución.
// Lo abre maospix-pantallas panel (botón de la barra o SUPER + SHIFT + P). Esc o un clic fuera lo cierran.
// Los cambios los aplica y los guarda maospix-pantallas (wlr-randr); al cambiar la resolución
// hay 15 s para confirmar: si no, vuelve a la anterior (por si la pantalla queda en negro).
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland

ShellRoot {
    id: raiz
    property var salidas: []
    property string pendienteSalida: ""   // resolución recién cambiada, esperando confirmación
    property string pendienteAnterior: ""
    property int cuenta: 0
    readonly property var escalas: [1, 1.25, 1.5, 1.75, 2]

    function leer() { lector.running = true }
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
    function cambiarModo(s, m) {
        var ant = actual(s)
        if (ant && ant.width === m.width && ant.height === m.height) return
        pendienteSalida = s.name
        pendienteAnterior = ant ? textoModo(ant) : ""
        cuenta = 15
        ejecutar(["modo", s.name, textoModo(m)])
    }
    function mantener() { pendienteSalida = ""; reloj.stop() }
    function volver() {
        if (pendienteSalida !== "" && pendienteAnterior !== "")
            ejecutar(["modo", pendienteSalida, pendienteAnterior])
        pendienteSalida = ""; reloj.stop()
    }

    Process {
        id: lector
        command: ["wlr-randr", "--json"]
        running: true
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    raiz.salidas = JSON.parse(this.text).filter(function(s) { return s.enabled })
                } catch (e) { raiz.salidas = [] }
            }
        }
    }
    Process {
        id: accion
        onExited: {
            raiz.leer()
            if (raiz.pendienteSalida !== "") reloj.restart()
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

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: (bloqueSalida.modelData.make ? bloqueSalida.modelData.make + " " : "")
                                  + (bloqueSalida.modelData.model || "") + "  ·  " + bloqueSalida.modelData.name
                            color: Rock.texto
                            font { family: Rock.fuente; pixelSize: 14; bold: true }
                        }

                        Text {
                            text: "ESCALA"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Row {
                            spacing: 8
                            Repeater {
                                model: raiz.escalas
                                delegate: Boton {
                                    required property var modelData
                                    texto: modelData + "x"
                                    ancho: 70
                                    activo: Math.abs((bloqueSalida.modelData.scale || 1) - modelData) < 0.01
                                    onPulsado: raiz.ejecutar(["escala", bloqueSalida.modelData.name, String(modelData)])
                                }
                            }
                        }

                        Text {
                            text: "RESOLUCIÓN"
                            color: Rock.tenue
                            font { family: Rock.fuente; pixelSize: 12; bold: true }
                        }
                        Flow {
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
                    }
                }

                // Confirmación tras cambiar la resolución
                Bloque {
                    visible: raiz.pendienteSalida !== ""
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

                Boton {
                    texto: "Más opciones (varias pantallas, posición, giro)…"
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
