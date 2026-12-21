#!/usr/bin/env python3
"""Genera la configuración de archinstall para MAOSPIX-ROCK-LABWC.

Usa los modelos del propio archinstall para que el JSON tenga siempre el formato
de la versión instalada en la ISO. Disposición fija (estilo Omarchy):
disco entero, partición de arranque FAT32 de 1 GiB en /boot (Limine o GRUB) y el resto en Btrfs
con subvolúmenes (@, @home, @log, @pkg), compresión zstd y snapshots con Snapper.

La contraseña llega por la variable de entorno MAOSPIX_CLAVE (no por argumentos,
para que no aparezca en la lista de procesos).
"""
import argparse
import json
import os
import shlex
import subprocess
import sys
from pathlib import Path

from archinstall.lib.disk.default_layouts import _boot_partition, get_default_btrfs_subvols
from archinstall.lib.disk.device_handler import device_handler
from archinstall.lib.models.device import (
    BtrfsMountOption,
    BtrfsOptions,
    DeviceModification,
    DiskLayoutConfiguration,
    DiskLayoutType,
    FilesystemType,
    ModificationStatus,
    PartitionModification,
    PartitionType,
    SnapshotConfig,
    SnapshotType,
)
from archinstall.lib.models.users import Password

PAQUETES = Path('/usr/share/maospix/instalador/paquetes.txt')
SERVICIOS = [
    'NetworkManager', 'bluetooth', 'sddm', 'ufw', 'fstrim.timer',
    'power-profiles-daemon', 'systemd-timesyncd',
    'cups.socket', 'avahi-daemon',      # impresoras (avahi encuentra las de la red)
]


def disposicion_disco(ruta: str) -> DiskLayoutConfiguration:
    dispositivo = device_handler.get_device(Path(ruta))
    if dispositivo is None:
        sys.exit(f'No se encontró el disco {ruta}')

    sector = dispositivo.device_info.sector_size
    libre = dispositivo.device_info.total_size
    gpt = device_handler.partition_table.is_gpt()
    if gpt:
        libre = libre.gpt_end()
    libre = libre.align()

    mod = DeviceModification(dispositivo, wipe=True)
    arranque = _boot_partition(sector, gpt)
    mod.add_partition(arranque)

    inicio = arranque.start + arranque.length
    raiz = PartitionModification(
        status=ModificationStatus.CREATE,
        type=PartitionType.PRIMARY,
        start=inicio,
        length=libre - inicio,
        mountpoint=None,
        fs_type=FilesystemType.BTRFS,
        mount_options=[BtrfsMountOption.compress.value],
    )
    raiz.btrfs_subvols = get_default_btrfs_subvols()
    mod.add_partition(raiz)

    return DiskLayoutConfiguration(
        config_type=DiskLayoutType.Default,
        device_modifications=[mod],
        btrfs_options=BtrfsOptions(snapshot_config=SnapshotConfig(SnapshotType.Snapper)),
    )


# Wi-Fi Broadcom antiguos (MacBooks y laptops viejas) que necesitan el driver propietario "wl".
# Solo estos: el paquete bloquea los drivers del kernel (brcmfmac, brcmsmac, b43…), así que con
# cualquier otra Broadcom (p. ej. BCM4313, 43224, 43225 o 4356) dejaría sin Wi-Fi a la PC.
BROADCOM_WL = {
    '4311', '4312', '4313', '4315',          # BCM4311 y BCM4312
    '4328', '4329', '432a',                  # BCM4321
    '432b', '432c', '432d',                  # BCM4322
    '4331',                                  # BCM4331
    '4358', '4359',                          # BCM43227 y BCM43228
    '4365',                                  # BCM43142
    '43a0', '43b1',                          # BCM4360 y BCM4352
}


def necesita_broadcom_wl(pci: Path = Path('/sys/bus/pci/devices')) -> bool:
    for d in pci.glob('*'):
        try:
            def leer(campo: str) -> str:
                return (d / campo).read_text().strip().removeprefix('0x')

            if leer('vendor') != '14e4' or not leer('class').startswith('0280'):
                continue
            # 4365 es la BCM43142, salvo con este subsistema: BCM4366, que usa brcmfmac del kernel
            if leer('subsystem_vendor') == '14e4' and leer('subsystem_device') == '4365':
                continue
            if leer('device') in BROADCOM_WL:
                return True
        except OSError:
            continue
    return False


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument('--disco', required=True)
    p.add_argument('--usuario', required=True)
    p.add_argument('--equipo', default='maospix')
    p.add_argument('--zona', default='America/Asuncion')
    p.add_argument('--teclado', default='la-latin1', help='mapa de teclado de consola')
    p.add_argument('--xkb', default='', help='distribución XKB para labwc (latam, es, us…)')
    p.add_argument('--variante', default='', help='variante XKB (intl…), opcional')
    p.add_argument('--idioma', default='es_PY.UTF-8')
    p.add_argument('--cargador', choices=['limine', 'grub'], default='limine')
    p.add_argument('--salida', required=True)
    a = p.parse_args()

    clave = os.environ.get('MAOSPIX_CLAVE', '')
    if not clave:
        sys.exit('Falta la contraseña (MAOSPIX_CLAVE)')

    paquetes = [
        linea.split('#')[0].strip()
        for linea in PAQUETES.read_text().splitlines()
        if linea.split('#')[0].strip()
    ]
    # En VirtualBox, sus herramientas de invitado (en una PC real no hacen falta)
    virt = subprocess.run(['systemd-detect-virt'], capture_output=True, text=True).stdout.strip()
    if virt == 'oracle':
        paquetes.append('virtualbox-guest-utils')
    # Wi-Fi Broadcom que el kernel no maneja: driver propietario (viene en el repo de la ISO)
    if necesita_broadcom_wl():
        paquetes.append('broadcom-wl-dkms')

    # GRUB: grub-btrfs pone las instantáneas en su menú (archinstall no lo instala con esta configuración)
    if a.cargador == 'grub':
        paquetes += ['grub-btrfs', 'inotify-tools']

    post = ['/usr/lib/maospix/maospix-post-instalacion', a.usuario, a.xkb, a.variante]

    config = {
        'archinstall-language': 'English',
        'script': 'guided',
        # removable: el arranque queda en EFI/BOOT/BOOTX64.EFI (funciona aunque la BIOS olvide sus entradas)
        'bootloader_config': {
            'bootloader': 'Limine' if a.cargador == 'limine' else 'Grub',
            'uki': False,
            'removable': True,
        },
        'disk_config': disposicion_disco(a.disco).json(),
        'hostname': a.equipo,
        'kernels': ['linux', 'linux-lts'],
        'locale_config': {'kb_layout': a.teclado, 'sys_lang': a.idioma, 'sys_enc': 'UTF-8'},
        'network_config': {'type': 'nm'},
        'ntp': True,
        'packages': paquetes,
        'services': SERVICIOS,
        'swap': {'enabled': True, 'algorithm': 'zstd'},
        'timezone': a.zona,
        'custom_commands': [shlex.join(post)],
    }

    credenciales = {
        'users': [{
            'username': a.usuario,
            'enc_password': Password(plaintext=clave).enc_password,
            'sudo': True,
            'groups': [],
        }],
    }

    salida = Path(a.salida)
    salida.mkdir(parents=True, exist_ok=True)
    (salida / 'user_configuration.json').write_text(json.dumps(config, indent=2, ensure_ascii=False))
    ruta_cred = salida / 'user_credentials.json'
    ruta_cred.write_text(json.dumps(credenciales, indent=2))
    ruta_cred.chmod(0o600)


if __name__ == '__main__':
    main()
