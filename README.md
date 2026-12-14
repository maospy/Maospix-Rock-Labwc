# MAOSPIX-ROCK-LABWC

Arch Linux puro con **labwc** (Wayland, ventanas flotantes) y un tema propio
**neo brutalista ROCK**: bordes gruesos, sombras duras sin desenfoque y colores
planos (fondo azul noche, rojo y granate, con cian y amarillo de acento).

> **Estado:** en desarrollo. Todavía no hay ISO publicada.
> Hermana de [MAOSPIX-ROCK-HYPRNOCT](https://github.com/maospy/Maospix-Rock-HyprNoct),
> de la que hereda el instalador y la base del sistema.

## Qué va a traer

- **Escritorio:** labwc con tema de ventanas ROCK.
- **Barra:** Waybar en "islas" (escritorios, reloj, CPU, RAM, red, volumen, batería) y un dock abajo.
- **Lanzador:** fuzzel. **Notificaciones:** mako. **Fondos:** swaybg.
- **Centro ROCK:** un menú con audio, redes, Bluetooth, pantallas, temas, fondos e "Instalar apps".
- **Temas:** se cambian con enlaces "tema actual", igual que en Omarchy.
- **Varias pantallas:** kanshi (perfiles automáticos) y nwg-displays.
- **Apps:** kitty, Brave Origin, Dolphin y Bazaar.
- **Sistema:** Btrfs con Snapper, zram, Limine o GRUB e instalador sin internet (gum + archinstall).

## Estructura

- `paquete/`: el paquete `maospix-arch-labwc` con toda la configuración.
- `config/`, `base/`: configuración de usuario (se copia a `/etc/skel`).
- `bin/`: programas propios (`maospix-*`).
- `sistema/`: archivos del sistema (os-release, SDDM, hooks, servicios).
- `instalador/`: el asistente de instalación.
- `iso/`, `iso.sh`: construcción de la ISO (`MAOSPIX_DEPURACION=0 bash iso.sh`).
- `PENDIENTES.md`: lo que falta pasar de Hyprland/Noctalia a labwc.

## Licencia

Software libre bajo la licencia [GPL-3.0](LICENSE). Ver [CREDITOS.md](CREDITOS.md).

MAOSPIX-ROCK-LABWC no es una edición oficial ni está afiliada con Arch Linux.
