# Pendientes: de HyprNoct a LABWC

Este repo nació como copia de MAOSPIX-ROCK-HYPRNOCT (2026-12-13). Ya se quitó lo propio de
Hyprland y Noctalia (`config/hypr`, `config/noctalia`, `config/walker`, `noctalia-plugins`,
`sistema/elephant`, `bin/maospix-widgets`, `referencia-kit`) y se renombró todo a LABWC.
La ISO usa sus propias rutas y sesión tmux (`iso-labwc`, `~/maospix-labwc-iso-*`) para no
pisar las de HyprNoct.

## Paso 2: escritorio
- [ ] `paquete/PKGBUILD`: cambiar dependencias (hyprland, noctalia, uwsm, xdg-desktop-portal-hyprland,
      hyprpicker, qtile) por labwc, waybar, fuzzel, mako, swaybg, swayidle, swaylock,
      xdg-desktop-portal-wlr, kanshi, nwg-displays, nm-applet, blueman, pwvucontrol.
- [ ] `config/labwc/`: rc.xml (atajos, tema), autostart, environment, menu.xml, themerc ROCK.
- [ ] `config/waybar/`: barra de islas + dock (config.jsonc, style.css) según la maqueta.
- [ ] `config/fuzzel/fuzzel.ini` y `config/mako/config` con el tema ROCK.
- [ ] `base/uwsm/env`: pasar las variables a `~/.config/labwc/environment`.
- [ ] `sistema/sddm`: sesión por defecto labwc.
- [ ] `instalador/paquetes.txt` e `iso/paquetes-aur.txt`: quitar lo de Hyprland/Noctalia.

## Paso 3: temas y fondos
- [ ] `bin/maospix-theme`: hoy escribe la paleta de Noctalia; pasarlo a enlaces
      (`~/.config/maospix/tema-actual`) y recargar waybar, mako, labwc y kitty.
- [ ] Comando de fondos con swaybg.
- [ ] `temas/`: crear el tema "ROCK Brutal" (oscuro, rojo #ff2d55, granate #9e1b32, cian, amarillo).

## Paso 4: Centro ROCK
- [ ] `bin/maospix-menu`: hoy usa walker/elephant; rehacerlo con fuzzel.
- [ ] `bin/maospix-apps`, `maospix-categorias`, `maospix-bienvenida`, `maospix-captura`: quitar llamadas a Hyprland.

## Paso 5: ISO
- [ ] Revisar `sistema/maospix-post-instalacion` y `instalador/` (menciones a Hyprland).
- [ ] Capturas nuevas en `docs/capturas/` y README.
- [ ] Primera ISO de prueba en VirtualBox.

Para ver lo que falta: `grep -rniE "hypr|noctalia|walker|elephant|uwsm" .`
