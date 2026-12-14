# fix for screen readers
if grep -Fqa 'accessibility=' /proc/cmdline &> /dev/null; then
    setopt SINGLE_LINE_ZLE
fi

~/.automated_script.sh

# MaosPix: en la primera consola se abre el instalador
if [[ $(tty) == /dev/tty1 ]]; then
    maospix-instalar
fi
