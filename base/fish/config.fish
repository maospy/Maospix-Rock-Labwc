# fish de MAOSPIX-ROCK-LABWC
if status is-interactive
    # Saludo: fastfetch con el escudo MaosPix
    function fish_greeting
        fastfetch
    end

    # Atajos útiles
    alias ls 'ls --color=auto'
    alias ll 'ls -lh --color=auto'
    alias la 'ls -lAh --color=auto'
    alias grep 'grep --color=auto'
    alias actualizar 'yay -Syu; flatpak update'  # repos de Arch, AUR y Flatpak
    alias limpiar 'sudo pacman -Rns (pacman -Qtdq)'
end
