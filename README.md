# MAOSPIX-ROCK-LABWC

Arch Linux puro con **labwc** (Wayland, ventanas flotantes) y un tema propio
**neo brutalista ROCK**: bordes gruesos, sombras duras sin desenfoque y colores
planos (fondo azul noche, rojo y granate, con cian y amarillo de acento).

> **Versión 1.0** (24 de diciembre de 2026), probada en PCs reales.
> **Descarga:** [SourceForge](https://sourceforge.net/projects/maospix-rock-labwc/files/)
> (la ISO y su archivo `.sha256`). **Página:** [maospix.org/labwc](https://maospix.org/labwc/)
>
> Hermana de [MAOSPIX-ROCK-HYPRNOCT](https://github.com/maospy/Maospix-Rock-HyprNoct),
> de la que hereda el instalador y la base del sistema.

![Escritorio de MAOSPIX-ROCK-LABWC: Dolphin y kitty con fastfetch, tema MaosPix](docs/capturas/escritorio.png)

## Qué trae

- **Escritorio:** labwc con tema de ventanas ROCK y menú propio con clic derecho en el escritorio.
- **Barra:** Waybar en "islas" tipo pegatina (botón ROCK, escritorios, CPU, RAM, temperatura,
  reloj, clima, volumen, batería y apagado) y un **dock** abajo que se configura con `maospix-dock`
  (añadir o quitar apps desde el Centro ROCK o con clic derecho sobre un icono).
- **Botones de la barra:** aviso de actualizaciones (solo aparece si hay; clic = actualizar todo),
  acceso remoto por SSH, mosaico, captura de pantalla, luz nocturna, pantallas y cafeína.
- **Mosaico** (`SUPER + SHIFT + T` o su botón): la ventana activa a la derecha y las demás a la
  izquierda; otra vez, todas vuelven a pantalla completa.
- **Primeros pasos:** al entrar por primera vez, un menú para conectarse a internet, elegir tema y
  fondo, instalar apps y ver los atajos (`SUPER + F1`).
- **Centro ROCK** (`SUPER + ALT + Espacio` o el botón ROCK): audio, redes, Bluetooth, pantallas,
  temas, fondos, capturas, portapapeles, utilidades, configuración y sistema, con fuzzel.
- **Lanzador:** fuzzel (`SUPER + Espacio`). **Notificaciones:** mako. **Fondos:** swaybg
  (`SUPER + CTRL + Espacio` pasa al siguiente).
- **Temas en formato Omarchy** (`colors.toml` + `backgrounds/`): `maospix-theme` pinta barra, dock,
  lanzador, notificaciones, terminal, ventanas, pantalla de bloqueo, apps GTK y Qt, Dolphin y btop. Se pueden instalar temas de
  Omarchy desde el Centro ROCK (y borrarlos). El de serie, **ROCK Brutal**, trae fondos voxel de Paraguay.
- **Cafeína:** un botón en la barra que evita el bloqueo y el apagado de pantalla, y se recuerda
  entre sesiones.
- **Pantalla de acceso (SDDM) y de bloqueo (swaylock)** con el mismo estilo ROCK.
- **Pantallas:** panel ROCK (escala, resolución, giro, posición y encendido; se recuerda) y
  wdisplays para acomodarlas arrastrándolas; kanshi para perfiles automáticos.
- **Apps:** kitty, Brave Origin, Dolphin y Bazaar (Flathub). Desde el Centro ROCK se instalan con
  un clic apps de desarrollo, IA, web, multimedia, oficina, redes y drivers.
- **Impresoras:** CUPS con búsqueda de impresoras de red (Centro ROCK → Configuración → Impresoras).
- **Sistema:** Btrfs con Snapper, zram, Limine o GRUB e instalador sin internet (gum + archinstall).

## Capturas

Tomadas en una PC real (GeForce 210 con nouveau, 1920x1080, tema MaosPix).

| | |
|---|---|
| ![Centro ROCK](docs/capturas/centro-rock.png) | ![Selector de temas](docs/capturas/temas.png) |
| **Centro ROCK** (`SUPER + ALT + Espacio`): todo el sistema en un menú | **Temas**: vista previa de cada uno; instalar uno de Omarchy o borrar uno descargado |
| ![Fondos con miniaturas](docs/capturas/fondos.png) | ![Ventanas en mosaico](docs/capturas/mosaico.png) |
| **Fondos** con miniaturas de los del tema activo | **Mosaico**: btop, editor y archivos lado a lado |

![Escritorio limpio con el fondo MaosPix-Rock](docs/capturas/fondo-maospix.png)

Escritorio limpio: barra arriba y dock abajo.

## Requisitos

- PC de 64 bits (x86_64), con UEFI o BIOS antigua (Limine o GRUB).
- 4 GB de RAM recomendados (2 GB como mínimo).
- 30 GB de disco recomendados. El instalador borra el disco que se elija.
- Un pendrive de 8 GB o más. No hace falta internet para instalar: todo viene en la ISO.
- Gráficos Intel y AMD funcionan sin configurar nada (también AMD antiguas, como la Radeon R7 430).
  NVIDIA vieja (GT 620): probada con gráficos seguros. NVIDIA moderna: sin probar.

### Adaptadores Wi-Fi

Los drivers vienen incluidos: no hay que instalar nada aparte.

| Adaptador | Estado |
|---|---|
| Cudy WU900H (AIC8800D80, `a69c:572c`) | Probado |
| Realtek RTL8821CU / RTL8811CU (`0bda:c811`) | Probado |
| Ralink RT5390 (laptop HP Pavilion g6) | Probado |
| Realtek RTL8812AU, 8814AU, 8822BU, 8851BU, 8852AU/BU/CU, 8922AU | Debería funcionar (driver de Linux) |
| MediaTek MT7601U, MT7612U, MT7921, MT7925 | Debería funcionar (driver de Linux) |
| Qualcomm Atheros (ath9k, ath10k, ath11k, ath12k) | Debería funcionar (driver de Linux) |
| Intel | Debería funcionar (driver de Linux) |
| Broadcom antiguos (BCM4311, 4312, 4321, 4322, 4331, 4352, 4360, 43142, 43227, 43228) | Sin probar. El instalador detecta la tarjeta y agrega su driver; **no hay Wi-Fi durante la instalación**, solo en el sistema instalado |

Algunos adaptadores USB se presentan primero como un disco con drivers de Windows. El sistema los
cambia solo a modo Wi-Fi; si no pasa, desconéctalo, espera 5 segundos y vuelve a conectarlo.
Para ver cuál tienes: `lsusb` (USB) o `lspci -nn` (interno).

## Instalación

1. Descarga la ISO y su archivo `.sha256` desde
   [SourceForge](https://sourceforge.net/projects/maospix-rock-labwc/files/), y comprueba que llegó bien:
   ```
   sha256sum -c maospix-rock-labwc-*-x86_64.iso.sha256
   ```
   Tiene que decir `La suma coincide` (o `OK`). En Windows: `certutil -hashfile archivo.iso SHA256`
   y compara el resultado con el del archivo `.sha256`.
2. Graba la ISO en un pendrive. Lo más fácil es [Ventoy](https://www.ventoy.net): se instala una
   vez en el pendrive y después solo se copia la ISO, como un archivo más. También sirven
   Rufus (en modo DD) o `dd` en Linux.
3. Arranca la PC desde el pendrive (tecla F12, F11, F8 o Esc al encender, según la marca) y elige
   **MAOSPIX-ROCK-LABWC**.
4. El instalador pregunta idioma, teclado, disco, red, usuario y contraseña, y muestra un resumen
   antes de empezar. Con Escape se vuelve al paso anterior.
5. Al terminar, reinicia y saca el pendrive.

### Si la pantalla queda en negro

Pasa con algunas tarjetas de video viejas, sobre todo NVIDIA (por ejemplo una GT 620 con un
monitor VGA conectado por adaptador): el driver no encuentra el monitor.

- Reinicia, y en el menú del pendrive elige **Instalar con gráficos seguros (nomodeset)**. La
  imagen es más básica (sin aceleración, resolución del firmware), pero funciona. El sistema
  instalado arranca también así.
- Para volver al modo normal (por ejemplo, después de cambiar de monitor o de tarjeta):
  **Centro ROCK → Configuración → Gráficos seguros**, y reinicia.
- Si instalaste en modo normal y una NVIDIA no encuentra ninguna pantalla al arrancar, el
  sistema pasa solo a gráficos seguros y reinicia una vez.

## Si algo se rompe: volver a una instantánea

El sistema guarda instantáneas (Snapper) antes y después de cada instalación o actualización,
cada hora y una del sistema recién instalado.

1. Reinicia. En el menú de arranque entra en **Instantáneas** y elige una de antes del problema.
   Cada una dice su número, fecha y qué la creó (por ejemplo `#12 · … · pacman -S programa`): al
   instalar o actualizar se crean dos con la misma hora, la de antes (número menor) y la de después.
   Arranca con una capa temporal en RAM: lo que hagas ahí se pierde al reiniciar.
2. Si el sistema funciona bien desde esa instantánea, abre **Centro ROCK → Sistema → Volver a
   una instantánea** (Btrfs Assistant; también con `btrfs-assistant` en una terminal). Ve a
   **Snapper** → **Browse/Restore**, elige la configuración **root** y la misma instantánea, y
   pulsa **Restore**.
3. Reinicia normalmente: el sistema vuelve a como estaba.
4. Cuando tengas internet, actualiza (**Centro ROCK → Sistema → Actualizar el sistema**). Los
   kernels están fuera de las instantáneas: si se actualizó el kernel después de la instantánea
   restaurada, la entrada de respaldo (kernel LTS) no arranca hasta actualizar. La entrada normal
   funciona igual.

Tus archivos personales (`/home`) no cambian al restaurar: solo vuelve el sistema.

## Errores y sugerencias

En [Issues](https://github.com/maospy/Maospix-Rock-Labwc/issues) de GitHub. Si puedes, incluye una
captura (botón de la cámara en la barra) y el modelo de la PC.

## Estructura

- `paquete/`: el paquete `maospix-arch-labwc` con toda la configuración.
- `config/`, `base/`: configuración de usuario (se copia a `/etc/skel`).
- `bin/`: programas propios (`maospix-*`).
- `sistema/`: archivos del sistema (os-release, SDDM, hooks, servicios).
- `instalador/`: el asistente de instalación.
- `iso/`, `iso.sh`: construcción de la ISO (`MAOSPIX_DEPURACION=0 bash iso.sh`).
- `temas/`: temas en formato Omarchy (ROCK Brutal es el de serie).
- `PENDIENTES.md`: lo que falta probar y mejorar.

## Licencia

Software libre bajo la licencia [GPL-3.0](LICENSE). Ver [CREDITOS.md](CREDITOS.md).

MAOSPIX-ROCK-LABWC no es una edición oficial ni está afiliada con Arch Linux.
