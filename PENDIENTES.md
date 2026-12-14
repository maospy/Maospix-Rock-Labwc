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
- [ ] Menú de clic derecho en el escritorio (`config/labwc/menu.xml`).
- [ ] Probar en VirtualBox: barra, dock, escritorios, teclado, capturas, bloqueo.

## Paso 3: temas y fondos
- [ ] `bin/maospix-theme`: hoy escribe la paleta de Noctalia; pasarlo a enlaces
      (`~/.config/maospix/tema-actual`) y recargar waybar, mako, labwc y kitty.
- [x] Comando de fondos con swaybg (`maospix-fondo`).
- [ ] `temas/`: crear el tema "ROCK Brutal" (oscuro, rojo #ff2d55, granate #9e1b32, cian, amarillo).

## Paso 4: Centro ROCK (hecho el 2026-12-14, falta probarlo a fondo)
- [x] `bin/maospix-menu` con fuzzel: apps, instalar apps, audio, red, Bluetooth, pantallas, fondos,
      capturas, portapapeles, utilidades, configuración, actualizar y sistema.
- [x] `maospix-apps`, `maospix-categorias` (gtk-launch), `maospix-bienvenida` (notify-send) sin walker/uwsm/Noctalia.
- [x] `maospix-fondo` (swaybg) y `maospix-reposo` (swayidle + cafeína); "No molestar" con un modo de mako.
- [ ] Temas en el Centro ROCK cuando esté `maospix-theme` (Paso 3).
- [ ] Emojis y luz nocturna (wlsunset): decidir si entran.

## Paso 5: ISO
- [ ] Revisar `sistema/maospix-post-instalacion` y `instalador/` (menciones a Hyprland).
- [ ] Capturas nuevas en `docs/capturas/` y README.
- [ ] Primera ISO de prueba en VirtualBox.

Para ver lo que falta: `grep -rniE "hypr|noctalia|walker|elephant|uwsm" .`
