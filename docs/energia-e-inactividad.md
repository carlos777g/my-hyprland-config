# Energía, inactividad y bloqueo

Hypridle tiene un único temporizador de inactividad: después de **600 segundos
(10 minutos)** apaga la pantalla con DPMS. Cuando detecta actividad, vuelve a
encenderla. No ejecuta `loginctl lock-session` ni suspende el equipo por tiempo
de inactividad.

El bloqueo es manual: `SUPER+X` ejecuta Hyprlock. Cerrar la tapa o elegir
Suspender en el menú de energía puede activar políticas de logind/ACPI ajenas a
Hypridle; esta configuración solo elimina el bloqueo y la suspensión
automáticos por inactividad.

El archivo correspondiente es `dotfiles/.config/hypr/hypridle.conf`. Hypridle
lee su configuración al iniciar; recargar Hyprland no recarga ese proceso. Para
aplicar un cambio sin cerrar sesión:

```sh
pkill -x hypridle
hyprctl dispatch exec hypridle
```
