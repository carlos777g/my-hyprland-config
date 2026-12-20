# Dependencias y fuentes

Instala solo lo que falte y utiliza los repositorios habilitados para Debian 13.
Los nombres de paquetes Debian pueden diferir de los nombres de los comandos.

## Componentes principales

| Componente/comando | Uso |
|---|---|
| Hyprland (`hyprctl`) | Compositor, atajos, recargas e IPC |
| Hyprpaper | Fondos de pantalla |
| Hypridle | Apagado de pantalla por inactividad |
| Hyprlock | Bloqueo manual |
| Waybar | Barra y módulos de sistema |
| Kitty | Terminal |
| Rofi | Launcher y menú de energía |
| Flameshot | Capturas interactivas |
| grim, slurp, wl-copy | Herramientas Wayland usadas por atajos/utilidades |
| brightnessctl | Control de brillo |
| WirePlumber (`wpctl`) | Control de audio |
| BlueZ | Estado Bluetooth para Waybar |
| systemd (`systemctl`, `loginctl`) | Acciones de energía manuales |

`amixer` (paquete `alsa-utils`) y `mpc` solo son necesarios para las acciones
correspondientes del menú Rofi si se usan. `feh` no es necesario para fijar
fondos bajo Wayland.

## Fuentes e iconos

Los archivos de configuración hacen referencia a JetBrainsMono Nerd Font,
Iosevka Nerd Font, Feather, Noto Sans Symbols2 y al tema de iconos Papirus.
Instala las fuentes por separado y verifica sus licencias antes de
redistribuirlas. Las fuentes y paquetes del sistema no se incluyen en este
repositorio.
