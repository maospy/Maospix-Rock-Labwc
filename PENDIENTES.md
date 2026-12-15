# Pendientes: de HyprNoct a LABWC

Este repo nació como copia de MAOSPIX-ROCK-HYPRNOCT (2026-12-13). Ya se quitó lo propio de
Hyprland y Noctalia (`config/hypr`, `config/noctalia`, `config/walker`, `noctalia-plugins`,
`sistema/elephant`, `bin/maospix-widgets`, `referencia-kit`) y se renombró todo a LABWC.
La ISO usa sus propias rutas y sesión tmux (`iso-labwc`, `~/maospix-labwc-iso-*`) para no
pisar las de HyprNoct.

## Paso 2: escritorio (hecho el 2026-12-13, falta probarlo en una ISO)
- [x] `paquete/PKGBUILD`: dependencias de labwc, Waybar, fuzzel, mako, swaybg, swayidle, swaylock,
      xdg-desktop-portal-wlr, kanshi, nwg-displays, nm-applet, blueman, polkit-gnome, cliphist.
- [x] `config/labwc/`: rc.xml (atajos como HyprNoct, 4 escritorios), autostart, environment.
- [x] Tema de ventanas `ROCK-Brutal` (`sistema/labwc-tema/`), sin sombras difusas.
- [x] `config/waybar/`: barra de islas + dock (config.jsonc, style.css) según la maqueta.
- [x] `config/fuzzel/fuzzel.ini`, `config/mako/config`, `config/swaylock/config`.
- [x] Sesión `MAOSPIX-ROCK` (`bin/maospix-sesion`): entorno, teclado de vconsole.conf,
      pixman sin GPU y ajustes para VirtualBox. SDDM la elige por defecto.
- [x] `maospix-apagar`, `maospix-portapapeles`, `maospix-atajos`, `maospix-captura` (sin hyprctl).
- [x] Fondo de serie `rock-brutal.png` (4K) y kitty opaca con colores ROCK.
- [x] Walker y Elephant fuera de `instalador/paquetes.txt` e `iso/paquetes-aur.txt`.
- [x] Menú de clic derecho en el escritorio (`config/labwc/menu.xml`): apps, Centro ROCK, fondos, temas, capturas, cafeína, configuración y salir.
- [ ] Probar en VirtualBox: barra, dock, escritorios, teclado, capturas, bloqueo.

## Paso 3: temas y fondos (hecho el 2026-12-14)
- [x] `bin/maospix-theme` para labwc: de `colors.toml` (formato Omarchy) escribe `waybar/tema.css`,
      `waybar/tema-modulos.jsonc`, `fuzzel/tema.ini`, `mako/tema`, `kitty/tema-actual.conf` y
      `labwc/themerc-override`, y recarga todo. Funciona con Paraguay, Itauguá y temas de Omarchy.
- [x] Comando de fondos con swaybg (`maospix-fondo`); Centro ROCK → Temas y Fondos.
- [x] Tema de serie `temas/rock-brutal` (los fondos de bloques se quitaron: no gustaron).
- [x] Fondos nuevos de ROCK Brutal: voxel de Paraguay hechos con ChatGPT, en 4K (01–06; el de serie es 01-lapacho). El fondo viejo con el nombre quedó como 07.
- [x] swaylock con los colores del tema: maospix-theme reescribe `config/swaylock/config` entero; la imagen es el fondo elegido (`~/.config/maospix/fondo`).
- [x] Vista previa (preview.png) de ROCK Brutal.
- [x] Nota: en modo desarrollo cambiar de tema modifica los archivos `tema*` del repo. La ISO se
      construye desde el último commit (git archive), así que esos cambios no se cuelan; al hacer
      commit, no incluirlos.

## Paso 4: Centro ROCK (hecho el 2026-12-14, falta probarlo a fondo)
- [x] `bin/maospix-menu` con fuzzel: apps, instalar apps, audio, red, Bluetooth, pantallas, fondos,
      capturas, portapapeles, utilidades, configuración, actualizar y sistema.
- [x] `maospix-apps`, `maospix-categorias` (gtk-launch), `maospix-bienvenida` (notify-send) sin walker/uwsm/Noctalia.
- [x] `maospix-fondo` (swaybg) y `maospix-reposo` (swayidle + cafeína); "No molestar" con un modo de mako.
- [x] Temas en el Centro ROCK.
- [x] Emojis: no entran (decisión del usuario). Luz nocturna: sí, con wlsunset (`maospix-luz-nocturna`, botón en la barra, SUPER + SHIFT + N).

## Paso 5: ISO
- [x] Revisar `sistema/maospix-post-instalacion` y `instalador/`: sin restos de Hyprland; paquetes comprobados; SDDM con estilo ROCK.
- [x] Capturas nuevas en `docs/capturas/` y README.
- [ ] Primera ISO de prueba en VirtualBox.

Para ver lo que falta: `grep -rniE "hypr|noctalia|walker|elephant|uwsm" .`
