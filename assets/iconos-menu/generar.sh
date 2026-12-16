#!/usr/bin/env bash
# Genera el tema de íconos MaosPix-menu: los íconos de los menús (fuzzel) ya dibujados en PNG.
# fuzzel dibuja los SVG de Papirus mucho más lento al moverse con las flechas (en una PC vieja,
# AMD FX-6300, el menú iba a saltos); con PNG del tamaño justo va casi como sin íconos.
# Hereda de Papirus-Dark: lo que no está aquí (los íconos de cada app) sale de Papirus.
#
# Volver a ejecutarlo al agregar un ícono a maospix-menu, maospix-apps o maospix-categorias.
# Necesita papirus-icon-theme y librsvg (rsvg-convert). Uso: bash assets/iconos-menu/generar.sh
set -euo pipefail
cd "$(dirname "$0")/../.."
DEST=assets/iconos-menu/MaosPix-menu
PAPIRUS=/usr/share/icons/Papirus
TAMANOS="30 60"   # line-height de fuzzel (30) y el doble para pantallas con escala 2

# Nombres de íconos que usan los menús
nombres() {
    grep -oE 'i=[A-Za-z0-9._-]+' bin/maospix-menu | cut -d= -f2
    sed -n '/^icono_seccion()/,/^}/p;/^icono_app()/,/^}/p' bin/maospix-apps |
        grep -oE 'echo [a-z][A-Za-z0-9._-]+' | cut -d' ' -f2
    sed -n '/^ICONO_TIPO/,/^}/p' bin/maospix-categorias | grep -oE "'[a-z][A-Za-z0-9.-]+'" | tr -d "'"
    echo system-search
}

rm -rf "$DEST"
falta=0
for t in $TAMANOS; do mkdir -p "$DEST/${t}x${t}/apps"; done
for n in $(nombres | sort -u); do
    case "$n" in
        maospix-*) svg="assets/iconos/${n#maospix-}.svg" ;;   # Claude, OpenAI, OpenCode (no están en Papirus)
        *) svg=$(find -L "$PAPIRUS-Dark/48x48" "$PAPIRUS-Dark/64x64" "$PAPIRUS-Dark/24x24" \
                     -name "$n.svg" -print -quit 2>/dev/null || true) ;;   # -Dark: los de acciones, claros
    esac
    if [[ ! -f $svg ]]; then echo "No encontrado: $n" >&2; falta=1; continue; fi
    for t in $TAMANOS; do rsvg-convert -w "$t" -h "$t" "$svg" -o "$DEST/${t}x${t}/apps/$n.png"; done
done

{
    echo "[Icon Theme]"
    echo "Name=MaosPix-menu"
    echo "Comment=Íconos de los menús de MaosPix en PNG (generado por assets/iconos-menu/generar.sh)"
    echo "Inherits=Papirus-Dark"
    printf 'Directories='; for t in $TAMANOS; do printf '%sx%s/apps,' "$t" "$t"; done | sed 's/,$//'; echo
    for t in $TAMANOS; do printf '\n[%sx%s/apps]\nSize=%s\nContext=Applications\nType=Fixed\n' "$t" "$t" "$t"; done
} > "$DEST/index.theme"

echo "$(ls "$DEST/30x30/apps" | wc -l) íconos en $DEST"
exit $falta
