# Pendientes de MAOSPIX-ROCK-LABWC

Este repo nació como copia de MAOSPIX-ROCK-HYPRNOCT (2026-12-13). La migración a labwc está
terminada: escritorio, temas, Centro ROCK, instalador e ISO funcionan y se instalaron en PCs
reales (AMD FX-6300 + Radeon R7 430, BIOS legacy + GRUB).

## Hecho desde la migración
- [x] Escritorio labwc + Waybar (islas y dock) + fuzzel + mako + swaylock / bloqueo Quickshell.
- [x] Temas al estilo Omarchy (`maospix-theme`): barra, lanzador, notificaciones, terminal,
      ventanas, bloqueo, apps GTK (claras u oscuras), apps Qt (qt6ct), Dolphin y KDE
      (esquema `MaosPix`) y btop.
- [x] Centro ROCK con íconos PNG propios (tema `MaosPix-menu`, rápido en PCs viejas).
- [x] Panel de pantallas (`maospix-pantallas`), luz nocturna, captura instantánea, SSH.
- [x] Mosaico: botón en la barra y SUPER + SHIFT + T.
- [x] Wi-Fi sin ahorro de energía (cortes del rtw88 por "beacon loss").
- [x] AMD antiguas con amdgpu (con Vulkan); radeon descartado (Chrome/Brave con cuadros negros).
- [x] Sin restos de Noctalia ni Hyprland en la configuración.

## Probar
- [ ] VirtualBox en Windows (la primera impresión de mucha gente).
- [x] Laptop real (HP Pavilion g6): brillo, tapa, suspender y volver, Wi-Fi, HDMI extendida/duplicada.
- [x] Tarjeta NVIDIA vieja (GT 620, Fermi) con monitor VGA: nouveau no ve el monitor y queda en negro;
      se resuelve con gráficos seguros (se mantienen desde la instalación, interruptor en el
      Centro ROCK y paso automático con maospix-graficos.service). Falta probar una NVIDIA moderna.
- [ ] Volver a una instantánea (snapper) desde Limine y desde GRUB (ya explicado en el README; falta probarlo).

## Mejoras
- [x] Aviso de actualizaciones en la barra (checkupdates); clic = actualizar.
- [x] Impresoras (cups, avahi) y fuentes asiáticas (wqy-microhei: 1,7 MB en vez de 190 MB).
- [x] Pantalla de bienvenida en el primer inicio: atajos, tema y fondo, instalar apps.
- [x] README para publicar: capturas, requisitos mínimos, cómo grabar con Ventoy, sha256 de
      cada ISO y dónde reportar errores.

## Recordatorio del modo desarrollo
Cambiar de tema o de dock reescribe archivos del repo (`config/*/tema*`,
`base/kitty/tema-actual.conf`, `config/waybar/dock.jsonc`). La ISO se construye desde el
último commit (git archive): nunca incluirlos en commits ni usar `git commit -a`.
