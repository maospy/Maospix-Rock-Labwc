// Pantalla de bloqueo de MAOSPIX-ROCK-LABWC (Quickshell, protocolo ext-session-lock-v1).
// Se lanza con maospix-bloquear, que pasa los colores del tema y el fondo en variables de entorno.
//   MAOSPIX_BLOQUEO_PRUEBA=1   en una ventana normal, sin bloquear (para ver el diseño)
//   MAOSPIX_BLOQUEO_AUTO=5     bloquea de verdad y se desbloquea solo a los 5 s (para probar)
import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Services.Pam

ShellRoot {
    id: raiz
    readonly property bool prueba: (Quickshell.env("MAOSPIX_BLOQUEO_PRUEBA") || "") !== ""
    readonly property int autoDesbloqueo: parseInt(Quickshell.env("MAOSPIX_BLOQUEO_AUTO") || "0") || 0

    property string clave: ""
    property string estado: ""      // "" | "comprobando" | "error"
    property string mensaje: ""
    signal fallo()

    function intentar() {
        if (estado === "comprobando" || clave === "") return
        estado = "comprobando"
        mensaje = "Comprobando…"
        pam.start()
    }
    function desbloquear() {
        bloqueo.locked = false
        Qt.quit()
    }

    // Autenticación con PAM (la misma contraseña de la sesión, /etc/pam.d/login)
    PamContext {
        id: pam
        onPamMessage: {
            if (this.responseRequired) this.respond(raiz.clave)
        }
        onCompleted: result => {
            if (result == PamResult.Success) {
                raiz.desbloquear()
            } else {
                raiz.clave = ""
                raiz.estado = "error"
                raiz.mensaje = result == PamResult.MaxTries
                    ? "Demasiados intentos: espera unos minutos"
                    : "Contraseña incorrecta"
                raiz.fallo()
            }
        }
        onError: {
            raiz.clave = ""
            raiz.estado = "error"
            raiz.mensaje = "No se pudo comprobar la contraseña"
            raiz.fallo()
        }
    }

    // El bloqueo de verdad: una superficie por monitor
    WlSessionLock {
        id: bloqueo
        locked: !raiz.prueba
        WlSessionLockSurface {
            color: Rock.fondo
            Pantalla { anchors.fill: parent; ctl: raiz }
        }
    }

    // Modo prueba: el mismo diseño en una ventana, sin bloquear nada
    FloatingWindow {
        visible: raiz.prueba
        implicitWidth: 1366
        implicitHeight: 768
        color: Rock.fondo
        Pantalla { anchors.fill: parent; ctl: raiz }
    }

    Timer {
        running: raiz.autoDesbloqueo > 0
        interval: raiz.autoDesbloqueo * 1000
        onTriggered: raiz.desbloquear()
    }
}
