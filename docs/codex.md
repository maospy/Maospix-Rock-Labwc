# Codex CLI en MAOSPIX-ROCK

## Cómo viene en MaosPix

- Codex **no viene instalado** en la ISO. Se instala desde el **Menú MaosPix → Instalar apps → IA → Codex**.
- Se usa el paquete **`openai-codex` del repositorio oficial `extra`** de Arch, no `openai-codex-bin` de AUR.
  Así `actualizar` lo mantiene al día con la versión estable de Arch, sin fijar ninguna versión.
- Hay una sola copia: `/usr/bin/codex`. Al instalarlo, `maospix-apps` avisa si encuentra otra en el PATH
  (npm, instaladores sueltos), para que la quites.
- La ISO **no lleva nada de `~/.codex`**: ni sesiones, ni `auth.json`, ni sockets, ni el daemon, ni cachés.
  Al construirla solo se copia el repositorio (`iso/construir.sh`); la configuración de usuario sale de `config/` y `base/`.
  Cada usuario genera su propio `~/.codex` y su daemon la primera vez que abre `codex`.
- Abre Codex siempre como tu usuario, **nunca con `sudo`**.

## Incidencia del 2026-12-11: "app server did not become ready"

**Síntoma.** Con `openai-codex-bin 0.175.0-1` (AUR) y el daemon `0.177.0`, al abrir `codex` salía:

```text
Error: app server did not become ready on
/home/USUARIO/.codex/app-server-control/app-server-control.sock
Connection reset by peer (os error 104)
```

`codex app-server daemon restart` no lo arreglaba. `codex doctor` mostraba bien la sesión, la red, la configuración
y el historial: solo fallaban el daemon y su socket.

**Solución que funcionó:**

1. Cambiar al paquete oficial (reemplaza al de AUR):
   ```bash
   sudo pacman -Syu openai-codex
   ```
2. Detener el daemon y comprobar que no quede ningún proceso:
   ```bash
   codex app-server daemon stop
   pgrep -af codex
   ```
3. **Mover** (no borrar) solo las carpetas del daemon, que se regeneran solas:
   ```bash
   mv ~/.codex/app-server-daemon           ~/.codex/app-server-daemon.bak
   mv ~/.codex/app-server-control          ~/.codex/app-server-control.bak
   mv ~/.codex/packages/app-server-daemon  ~/.codex/packages/app-server-daemon.bak
   ```
4. Abrir `codex` de nuevo. El daemon se crea otra vez y arranca sin error.

La causa exacta no se confirmó. Probablemente quedaron restos del daemon de una versión anterior.

**Precauciones:**

- No borres `~/.codex` entero: ahí están tu sesión (`auth.json`), tu configuración y tus conversaciones.
- `codex --no-daemon` sirve **solo para diagnosticar**. No lo uses como solución permanente.
- Si todo funciona, puedes borrar las carpetas `.bak` después.
- Comprueba que `~/.codex` sea tuyo y no de root: `ls -ld ~/.codex`. Si dice `root`, alguien abrió Codex con `sudo`.
  Arréglalo con `sudo chown -R "$USER": ~/.codex`.

## Comprobación tras instalar

```bash
type -a codex          # debe mostrar solo /usr/bin/codex
codex --version
codex doctor
codex                  # inicio normal, sin --no-daemon
```
