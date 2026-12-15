#!/usr/bin/env bash
# driver-cudy-vivo.sh: mete el driver del Cudy WU900H (AIC8800D80 MCU1) en el sistema EN VIVO de la ISO,
# para poder usar ese Wi-Fi durante la instalación.
#
# El sistema instalado lo recibe por DKMS (paquete aic8800d80-mcu1-dkms). En la ISO no: DKMS necesita
# los headers del kernel y gcc (~150 MB más). Aquí se compila el módulo una sola vez, para el kernel
# exacto que lleva la ISO, y se copia ya hecho (unos pocos MB) junto con su firmware y su regla udev.
# mkarchiso copia airootfs/ antes de instalar los paquetes, así que el depmod del paquete linux
# ya registra estos módulos.
#
# Uso (como usuario normal; lo llama construir.sh): driver-cudy-vivo.sh HEADERS.pkg AIC.pkg AIROOTFS TRABAJO
set -euo pipefail
HEADERS=$1 AIC=$2 AIROOTFS=$3 D="$4/cudy-vivo"

rm -rf -- "$D"; mkdir -p "$D/headers" "$D/aic"
bsdtar -xf "$HEADERS" -C "$D/headers" usr/lib/modules
bsdtar -xf "$AIC" -C "$D/aic"
KVER=$(ls "$D/headers/usr/lib/modules")
FUENTE=$(echo "$D"/aic/usr/src/aic8800-*)
echo "    driver del Cudy para el sistema en vivo: compilando para el kernel $KVER"
# Sin BTF (información de depuración): necesitaría pahole y el driver no la usa.
if ! make -C "$FUENTE/drivers/aic8800" KVER="$KVER" KDIR="$D/headers/usr/lib/modules/$KVER/build" \
        CONFIG_DEBUG_INFO_BTF_MODULES= -j"$(nproc)" >"$D/compilacion.log" 2>&1; then
    echo "    ERROR compilando el driver del Cudy (ver $D/compilacion.log)" >&2
    exit 1
fi
DEST="$AIROOTFS/usr/lib/modules/$KVER/updates/cudy"
rm -rf -- "$DEST"; mkdir -p "$DEST"
find "$FUENTE/drivers/aic8800" -name '*.ko' -exec install -m644 -t "$DEST" {} +
strip --strip-debug "$DEST"/*.ko
# Firmware y regla udev (saca al adaptador del "modo CD de drivers"), igual que en el paquete
mkdir -p "$AIROOTFS/usr/lib/firmware" "$AIROOTFS/usr/lib/udev/rules.d"
rm -rf -- "$AIROOTFS/usr/lib/firmware/aic8800D80"
cp -r "$D/aic/usr/lib/firmware/aic8800D80" "$AIROOTFS/usr/lib/firmware/"
install -m644 "$D/aic/usr/lib/udev/rules.d/aic.rules" "$AIROOTFS/usr/lib/udev/rules.d/aic.rules"
echo "$KVER" > "$D/kernel"
echo "    listo: $(ls "$DEST" | tr '\n' ' ')($(du -sh "$DEST" | cut -f1))"
rm -rf -- "$D/headers"
