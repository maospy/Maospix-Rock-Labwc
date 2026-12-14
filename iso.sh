#!/usr/bin/env bash
# Compila la ISO de MaosPix dentro de tmux (sesión "iso-labwc"), o vuelve a ella si ya está corriendo.
# Uso:  bash iso.sh   (desde la carpeta maospix-hyprNoct)
# ISO pública, sin la llave de depuración:  MAOSPIX_DEPURACION=0 bash iso.sh
# Dentro de tmux: Ctrl + B, soltar, D  -> la deja trabajando sola y vuelves a la terminal.
# El avance queda también en ~/maospix-labwc-iso.log

[[ $TERM == xterm-kitty ]] && export TERM=xterm-256color   # tmux no conoce la terminal kitty

if tmux has-session -t iso-labwc 2>/dev/null; then
    echo "La compilación ya está en marcha: entrando a verla…"
    exec tmux attach -t iso-labwc
fi
exec tmux new-session -s iso-labwc "cd $(printf %q "$(dirname "$(readlink -f "$0")")") && MAOSPIX_DEPURACION=${MAOSPIX_DEPURACION:-1} bash iso/construir.sh 2>&1 | tee ~/maospix-labwc-iso.log; echo; echo 'Terminó. Escribe exit para cerrar.'; bash"
