#!/usr/bin/env bash
# Construye la ISO (instalador sin internet) de MAOSPIX-ROCK-LABWC.
# Uso (como usuario normal, en una terminal: pedirá la contraseña de sudo una vez):
#     bash iso/construir.sh 2>&1 | tee ~/maospix-labwc-iso.log
# Resultado: ~/maospix-labwc-iso-salida/maospix-rock-labwc-FECHA-x86_64.iso (+ .sha256)
#
# La ISO lleva dentro un repo con TODOS los paquetes del sistema instalado (y sus dependencias),
# descargados en cada construcción a una caché que se conserva entre construcciones
# (/var/cache/maospix-iso-paquetes), así que solo se baja lo que cambió.
set -euo pipefail

REPO=$(dirname -- "$(dirname -- "$(realpath -e -- "${BASH_SOURCE[0]}")")")
TRABAJO="${MAOSPIX_TRABAJO:-$HOME/maospix-labwc-iso-trabajo}"
SALIDA="${MAOSPIX_SALIDA:-$HOME/maospix-labwc-iso-salida}"
CACHE="${MAOSPIX_CACHE:-/var/cache/maospix-iso-paquetes}"

[[ $EUID -ne 0 ]] || { echo "Ejecutar como usuario normal (el script usa sudo solo para lo que lo necesita)." >&2; exit 1; }
for h in mkarchiso makepkg repo-add sha256sum paccache; do
    command -v "$h" >/dev/null || { echo "Falta $h. Instalar: sudo pacman -S --needed archiso base-devel pacman-contrib" >&2; exit 1; }
done

echo "==> Limpiando el área de trabajo $TRABAJO"
if [[ -d "$TRABAJO" ]]; then sudo rm -rf -- "$TRABAJO"; fi
mkdir -p "$TRABAJO"/{paquete,repo} "$SALIDA"

echo "==> 1/5 Construyendo el paquete maospix-arch-labwc"
# makepkg toma los archivos del repo ($startdir/..): se copia a un lugar temporal el ÚLTIMO COMMIT
# (git archive), no la carpeta tal cual. En modo desarrollo cambiar de tema o de dock reescribe
# archivos del repo (config/*/tema*, dock.jsonc): así no se cuelan en la ISO.
mkdir -p "$TRABAJO/fuente"
if [[ -n $(git -C "$REPO" status --porcelain) ]]; then
    echo "    Aviso: estos cambios sin commit NO van a la ISO:"
    git -C "$REPO" status --short | sed 's/^/      /'
fi
echo "    Commit: $(git -C "$REPO" log -1 --format='%h %s')"
git -C "$REPO" archive --format=tar HEAD | tar -C "$TRABAJO/fuente" -xf -
( cd "$TRABAJO/fuente/paquete" && PKGDEST="$TRABAJO/repo" makepkg -f --nodeps --noconfirm >/dev/null )

echo "==> 1/5 (AUR) Compilando los paquetes de AUR (iso/paquetes-aur.txt)"
# Se descarga la receta más reciente de cada uno; lo ya compilado se reutiliza.
# Al repo de la ISO va solo lo que pide instalador/paquetes.txt (una receta puede dar varios).
AUR_CACHE="${MAOSPIX_AUR_CACHE:-$HOME/.cache/maospix-aur}"
mkdir -p "$AUR_CACHE"/{recetas,paquetes,fuentes}
# Sin paquetes de depuración (-debug): no hacen falta y las recetas divididas se quejan
MAKEPKG_AUR="$TRABAJO/makepkg-aur.conf"
{ cat /etc/makepkg.conf; echo 'OPTIONS+=(!debug)'; } > "$MAKEPKG_AUR"
PEDIDOS=" $(sed 's/#.*//' "$REPO/instalador/paquetes.txt" | tr -s ' \t' '\n' | sed '/^$/d' | tr '\n' ' ') "
while read -r receta; do
    rm -rf -- "$AUR_CACHE/recetas/$receta"
    curl -sfL --max-time 60 "https://aur.archlinux.org/cgit/aur.git/snapshot/$receta.tar.gz" \
        | tar -xz -C "$AUR_CACHE/recetas" \
        || { echo "No se pudo descargar la receta de AUR '$receta'" >&2; exit 1; }
    (
        cd "$AUR_CACHE/recetas/$receta"
        export PKGDEST="$AUR_CACHE/paquetes" SRCDEST="$AUR_CACHE/fuentes"
        mapfile -t archivos < <(makepkg --config "$MAKEPKG_AUR" --packagelist)
        falta=0
        for f in "${archivos[@]}"; do [[ -f $f ]] || falta=1; done
        if (( falta )); then
            echo "    compilando $receta"
            makepkg --config "$MAKEPKG_AUR" -f --nodeps --noconfirm >/dev/null
        else
            echo "    $receta: ya compilado"
        fi
        for f in "${archivos[@]}"; do
            nombre=$(bsdtar -xOf "$f" .PKGINFO | sed -n 's/^pkgname = //p')
            if [[ $PEDIDOS == *" $nombre "* ]]; then cp "$f" "$TRABAJO/repo/"; fi
        done
    )
done < <(sed 's/#.*//' "$REPO/iso/paquetes-aur.txt" | tr -s ' \t' '\n' | sed '/^$/d')
# Recetas propias de MaosPix (paquetes-propios/*/PKGBUILD), p. ej. el driver del Cudy WU900H.
# Se compilan igual que las de AUR, en una copia (así no quedan restos en el repositorio).
for receta in "$REPO"/paquetes-propios/*/PKGBUILD; do
    [[ -f $receta ]] || continue
    nombre_receta=$(basename "$(dirname "$receta")")
    rm -rf -- "$AUR_CACHE/recetas/$nombre_receta"
    cp -r "$(dirname "$receta")" "$AUR_CACHE/recetas/$nombre_receta"
    (
        cd "$AUR_CACHE/recetas/$nombre_receta"
        export PKGDEST="$AUR_CACHE/paquetes" SRCDEST="$AUR_CACHE/fuentes"
        mapfile -t archivos < <(makepkg --config "$MAKEPKG_AUR" --packagelist)
        falta=0
        for f in "${archivos[@]}"; do [[ -f $f ]] || falta=1; done
        if (( falta )); then
            echo "    compilando $nombre_receta (receta propia)"
            makepkg --config "$MAKEPKG_AUR" -f --nodeps --noconfirm >/dev/null
        else
            echo "    $nombre_receta: ya compilado"
        fi
        for f in "${archivos[@]}"; do
            nombre=$(bsdtar -xOf "$f" .PKGINFO | sed -n 's/^pkgname = //p')
            if [[ $PEDIDOS == *" $nombre "* ]]; then cp "$f" "$TRABAJO/repo/"; fi
        done
    )
done
# Copias viejas: se quedan solo las versiones actuales
find "$AUR_CACHE/paquetes" -name '*.pkg.tar.zst' -mtime +30 -delete 2>/dev/null || true

repo-add -q "$TRABAJO/repo/maospix-local.db.tar.gz" "$TRABAJO"/repo/*.pkg.tar.zst
ls -1 "$TRABAJO/repo" | grep -v '^maospix-local'

echo "==> 2/5 Preparando el perfil"
PERFIL="$TRABAJO/perfil"
cp -a "$REPO/iso/perfil" "$PERFIL"
sed -i "s|@REPO_LOCAL@|$TRABAJO/repo|" "$PERFIL/pacman.conf"
# Tema MaosPix para el GRUB de la ISO (UEFI): mkarchiso copia grub/ a /boot/grub de la ISO
install -d "$PERFIL/grub/themes"
cp -r "$REPO/assets/boot/grub/maospix" "$PERFIL/grub/themes/maospix"
# Módulo smbios para que el GRUB de la ISO detecte VirtualBox (ver grub/grub.cfg)
install -Dm644 /usr/lib/grub/x86_64-efi/smbios.mod "$PERFIL/grub/x86_64-efi/smbios.mod"
# Instalador
install -Dm755 "$REPO/instalador/maospix-instalar" "$PERFIL/airootfs/usr/local/bin/maospix-instalar"
install -Dm644 "$REPO/instalador/maospix-generar-config.py" "$REPO/instalador/paquetes.txt" \
               -t "$PERFIL/airootfs/usr/share/maospix/instalador/"
# Identidad MAOSPIX-ROCK (del último commit): el logo en Braille y la fuente de consola que lo
# puede dibujar (la carga /etc/vconsole.conf). Las herramientas de assets/branding/herramientas no van.
MARCA="$TRABAJO/fuente/assets/branding"
install -Dm644 "$MARCA/maospix-rock-tty.ansi" "$MARCA/maospix-rock.ansi" -t "$PERFIL/airootfs/usr/share/maospix/branding/"
install -Dm644 "$MARCA/maospix-rock16.psfu.gz" -t "$PERFIL/airootfs/usr/share/kbd/consolefonts/"
# Wi-Fi sin ahorro de energía también en el sistema en vivo (cortes con Realtek rtw88)
install -Dm644 "$TRABAJO/fuente/sistema/red/maospix-wifi.conf" -t "$PERFIL/airootfs/etc/NetworkManager/conf.d/"
install -Dm644 "$TRABAJO/fuente/sistema/red/maospix-rtw88.conf" -t "$PERFIL/airootfs/etc/modprobe.d/"
# Bienvenida de la consola: el logo (16 colores) encima del texto de /etc/motd
{ echo; sed 's/^/  /' "$MARCA/maospix-rock-tty.ansi"; cat "$PERFIL/airootfs/etc/motd"; } > "$PERFIL/motd.nuevo"
mv "$PERFIL/motd.nuevo" "$PERFIL/airootfs/etc/motd"
# Lista de lo que hay que meter en el repo de la ISO: paquetes del sistema + los que pone archinstall
LISTA="$TRABAJO/paquetes-instalacion.txt"
# Los paquetes propios (MaosPix y los de AUR) no se "descargan" (pacman no copia paquetes de
# repos file://): se piden sus dependencias y los paquetes se copian aparte al repo de la ISO.
PROPIOS="$TRABAJO/paquetes-propios.txt"     # nombres y "provides" de los paquetes propios
DEPS_PROPIOS="$TRABAJO/dependencias-propios.txt"
: > "$PROPIOS"; : > "$DEPS_PROPIOS"
for f in "$TRABAJO"/repo/*.pkg.tar.zst; do
    bsdtar -xOf "$f" .PKGINFO > "$TRABAJO/pkginfo"
    sed -n 's/^pkgname = //p; s/^provides = //p' "$TRABAJO/pkginfo" | sed 's/[<>=].*//' >> "$PROPIOS"
    sed -n 's/^depend = //p' "$TRABAJO/pkginfo" | sed 's/[<>=].*//' >> "$DEPS_PROPIOS"
done
sort -u -o "$PROPIOS" "$PROPIOS"
{
    cat "$REPO/instalador/paquetes.txt" "$REPO/iso/paquetes-extra-instalacion.txt" | sed 's/#.*//' | tr -s ' \t' '\n'
    cat "$DEPS_PROPIOS"
} | sed '/^$/d' | sort -u | grep -vxF -f "$PROPIOS" > "$LISTA"
# pacman.conf para descargar: el del perfil, sin el repo local
CONF_DESCARGA="$TRABAJO/pacman-descarga.conf"
awk '/^\[maospix-local\]/{salta=1; next} /^\[/{salta=0} !salta' "$PERFIL/pacman.conf" > "$CONF_DESCARGA"
echo "    $(wc -l < "$LISTA") paquetes pedidos (más sus dependencias)"

# ISO de prueba: deja entrar por SSH como root con la clave de esta PC (para revisar registros).
# Para una ISO pública: MAOSPIX_DEPURACION=0 bash iso/construir.sh
if [[ "${MAOSPIX_DEPURACION:-1}" == 1 && -s "$HOME/.ssh/id_ed25519.pub" ]]; then
    echo "    (ISO de PRUEBA: con acceso SSH de depuración para root)"
    install -Dm600 "$HOME/.ssh/id_ed25519.pub" "$PERFIL/airootfs/root/.ssh/authorized_keys"
    sed -i 's|^file_permissions=(|file_permissions=(\n  ["/root/.ssh"]="0:0:700"\n  ["/root/.ssh/authorized_keys"]="0:0:600"|' \
        "$PERFIL/profiledef.sh"
fi

echo "==> 3/5 y 4/5: repo sin internet y mkarchiso (pide sudo una sola vez; tarda bastante)"
# Todo lo que necesita root va en una sola llamada a sudo: si no, tras ~20 min de mkarchiso
# el permiso de sudo ya expiró y pediría la contraseña otra vez al final.
U_ID=$(id -u); G_ID=$(id -g)
sudo sh -c '
    set -e
    T=$1 P=$2 U=$3 G=$4 CACHE=$5 LISTA=$6 S=$7
    OFF="$P/airootfs/opt/maospix/repo"
    DB="$T/pacman-db"
    mkdir -p "$DB" "$CACHE" "$OFF"
    # Base de datos de pacman vacía: así -Sw descarga TODAS las dependencias, no solo lo que falta aquí
    PAC="pacman --config $T/pacman-descarga.conf --dbpath $DB --cachedir $CACHE --logfile $T/pacman-descarga.log --noconfirm"
    echo "==> 3/5 Descargando los paquetes del sistema a la caché $CACHE"
    $PAC -Sy >/dev/null
    $PAC -Sw --needed $(cat "$LISTA")
    echo "    Copiando al repo de la ISO…"
    $PAC -Sp --print-format "%f" $(cat "$LISTA") > "$T/archivos.txt"
    while read -r f; do
        if [ -f "$CACHE/$f" ]; then cp "$CACHE/$f" "$OFF/"
        else echo "FALTA $f" >&2; exit 1; fi
    done < "$T/archivos.txt"
    cp "$T"/repo/*.pkg.tar.zst "$OFF/"      # el paquete MaosPix
    repo-add -q "$OFF/maospix-local.db.tar.gz" "$OFF"/*.pkg.tar.zst
    echo "    $(wc -l < "$T/archivos.txt") paquetes, $(du -sh "$OFF" | cut -f1) en el repo de la ISO"
    # En la caché se queda solo la última versión de cada paquete
    paccache -q -r -k1 -c "$CACHE" || true

    # Driver del Cudy WU900H en el sistema EN VIVO (para instalar con ese Wi-Fi). Se compila como el
    # usuario, para el kernel que va a llevar la ISO (el de los headers recién descargados).
    H=$(grep "^linux-headers-[0-9]" "$T/archivos.txt" | head -1)
    K=$(grep "^linux-[0-9]" "$T/archivos.txt" | head -1)
    AIC=$(ls "$T"/repo/aic8800d80-mcu1-dkms-*.pkg.tar.zst 2>/dev/null | head -1)
    CUDY_OK=0
    if [ -n "$H" ] && [ -n "$AIC" ] && [ "${H#linux-headers-}" = "${K#linux-}" ] && \
       setpriv --reuid="$U" --regid="$G" --clear-groups bash "$S" "$CACHE/$H" "$AIC" "$P/airootfs" "$T"; then
        CUDY_OK=1
    else
        echo "    AVISO: la ISO irá SIN el driver del Cudy en el sistema en vivo (el sistema instalado sí lo tendrá)" >&2
    fi

    echo "==> 4/5 mkarchiso"
    unshare --mount --propagation private -- mkarchiso -v -w "$T/work" -o "$T/iso" "$P"
    # Comprobación: el kernel de la ISO tiene que ser el mismo para el que se compiló el driver
    if [ "$CUDY_OK" = 1 ]; then
        KV=$(cat "$T/cudy-vivo/kernel")
        if [ -d "$T/work/x86_64/airootfs/usr/lib/modules/$KV/kernel" ] && \
           grep -q "aic8800_fdrv" "$T/work/x86_64/airootfs/usr/lib/modules/$KV/modules.dep"; then
            echo "    driver del Cudy en el sistema en vivo: OK (kernel $KV)"
        else
            echo "    AVISO: el driver del Cudy NO quedó registrado en el kernel de la ISO" >&2
        fi
    fi
    chown -R "$U:$G" "$T/iso"
    rm -rf -- "$T/work" "$DB"
' maospix "$TRABAJO" "$PERFIL" "$U_ID" "$G_ID" "$CACHE" "$LISTA" "$REPO/iso/driver-cudy-vivo.sh"

echo "==> 5/5 Resultado"
# Las ISOs anteriores pasan a anteriores/ para que en la carpeta quede solo la nueva
mkdir -p "$SALIDA/anteriores"
find "$SALIDA" -maxdepth 1 -name '*.iso*' -exec mv -t "$SALIDA/anteriores/" {} +
ISO_ORIG=$(ls -1 "$TRABAJO"/iso/*.iso | head -1)
ISO="$SALIDA/maospix-rock-labwc-$(date +%Y.%m.%d-%H%M)-x86_64.iso"
mv -- "$ISO_ORIG" "$ISO"
( cd "$SALIDA" && sha256sum "$(basename "$ISO")" > "$(basename "$ISO").sha256" )
ls -lh "$ISO"
cat "$ISO.sha256"
echo "Listo."
