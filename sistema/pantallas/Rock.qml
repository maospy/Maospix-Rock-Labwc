// Colores del panel (los mismos de la pantalla de bloqueo). Los pasa maospix-pantallas en variables
// de entorno (las escribe maospix-theme en ~/.config/maospix/bloqueo-colores al cambiar de tema).
pragma Singleton
import QtQuick
import Quickshell

Singleton {
    function v(nombre, reserva) { var x = Quickshell.env(nombre); return x ? x : reserva }
    readonly property color fondo: v("ROCK_FONDO", "#0a0c18")
    readonly property color isla: v("ROCK_ISLA", "#161b2e")
    readonly property color contorno: v("ROCK_CONTORNO", "#05060c")
    readonly property color texto: v("ROCK_TEXTO", "#eef2fb")
    readonly property color tenue: v("ROCK_TENUE", "#7d869f")
    readonly property color acento: v("ROCK_ACENTO", "#22e8ff")
    readonly property color amarillo: v("ROCK_AMARILLO", "#ffe14d")
    readonly property color rojo: v("ROCK_ROJO", "#ff2d55")
    readonly property color granate: v("ROCK_GRANATE", "#9e1b32")
    readonly property color sombra: v("ROCK_SOMBRA", "#7d869f")
    readonly property color sobreAcento: v("ROCK_SOBRE_ACENTO", "#05060c")
    readonly property color sobreAmarillo: v("ROCK_SOBRE_AMARILLO", "#05060c")
    readonly property string fuente: "Chakra Petch"
    readonly property string fondoImagen: v("MAOSPIX_FONDO", "")
    readonly property string logo: v("MAOSPIX_LOGO", "/usr/share/maospix/logo/maospix-512.png")
    readonly property string usuario: v("USER", "")
}
