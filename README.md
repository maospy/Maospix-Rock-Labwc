# MAOSPIX-ROCK-LABWC

Arch Linux puro con **labwc** (Wayland, ventanas flotantes) y un tema propio
**neo brutalista ROCK**: bordes gruesos, sombras duras sin desenfoque y colores
planos (fondo azul noche, rojo y granate, con cian y amarillo de acento).

> **Estado:** en desarrollo. Todavía no hay ISO publicada.
> Hermana de [MAOSPIX-ROCK-HYPRNOCT](https://github.com/maospy/Maospix-Rock-HyprNoct),
> de la que hereda el instalador y la base del sistema.

![Escritorio de MAOSPIX-ROCK-LABWC con el tema ROCK Brutal](docs/capturas/escritorio.png)

## Qué trae

- **Escritorio:** labwc con tema de ventanas ROCK y menú propio con clic derecho en el escritorio.
- **Barra:** Waybar en "islas" tipo pegatina (botón ROCK, escritorios, reloj, cafeína, CPU, RAM,
  volumen, batería y apagado) y un **dock** abajo que se configura con `maospix-dock`
  (añadir o quitar apps desde el Centro ROCK o con clic derecho sobre un icono).
- **Centro ROCK** (`SUPER + ALT + Espacio` o el botón ROCK): audio, redes, Bluetooth, pantallas,
  temas, fondos, capturas, portapapeles, utilidades, configuración y sistema, con fuzzel.
- **Lanzador:** fuzzel (`SUPER + Espacio`). **Notificaciones:** mako. **Fondos:** swaybg
  (`SUPER + CTRL + Espacio` pasa al siguiente).
- **Temas en formato Omarchy** (`colors.toml` + `backgrounds/`): `maospix-theme` pinta barra, dock,
  lanzador, notificaciones, terminal, ventanas y pantalla de bloqueo. Se pueden instalar temas de
  Omarchy desde el Centro ROCK. El de serie, **ROCK Brutal**, trae fondos voxel de Paraguay.
- **Cafeína:** un botón en la barra que evita el bloqueo y el apagado de pantalla, y se recuerda
  entre sesiones.
- **Pantalla de acceso (SDDM) y de bloqueo (swaylock)** con el mismo estilo ROCK.
- **Pantallas:** panel ROCK (escala, resolución, giro, posición y encendido; se recuerda) y
  wdisplays para acomodarlas arrastrándolas; kanshi para perfiles automáticos.
- **Apps:** kitty, Brave Origin, Dolphin y Bazaar (Flathub).
- **Sistema:** Btrfs con Snapper, zram, Limine o GRUB e instalador sin internet (gum + archinstall).

![Pantalla de acceso](docs/capturas/acceso.png)

## Estructura

- `paquete/`: el paquete `maospix-arch-labwc` con toda la configuración.
- `config/`, `base/`: configuración de usuario (se copia a `/etc/skel`).
- `bin/`: programas propios (`maospix-*`).
- `sistema/`: archivos del sistema (os-release, SDDM, hooks, servicios).
- `instalador/`: el asistente de instalación.
- `iso/`, `iso.sh`: construcción de la ISO (`MAOSPIX_DEPURACION=0 bash iso.sh`).
- `temas/`: temas en formato Omarchy (ROCK Brutal es el de serie).
- `PENDIENTES.md`: lo que falta para la primera ISO.

## Licencia

Software libre bajo la licencia [GPL-3.0](LICENSE). Ver [CREDITOS.md](CREDITOS.md).

MAOSPIX-ROCK-LABWC no es una edición oficial ni está afiliada con Arch Linux.
