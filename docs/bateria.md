# Batería y notificaciones

Waybar muestra el porcentaje y un icono de carga. Cuando el estado es
`charging`, el módulo se distingue con fondo verde. Hyprland inicia Dunst al
arrancar la sesión; `dunstify` entrega los avisos del script
`~/.config/scripts/battery-notify.sh`.

Los avisos también reproducen a volumen moderado el sonido `message.oga` del
tema del sistema (`/usr/share/sounds/freedesktop/stereo/message.oga`) mediante
`paplay`. Si el reproductor o el archivo no están disponibles, la notificación
visual sigue funcionando sin sonido.

## Avisos

- **Alimentación conectada**: informa que el equipo está conectado y muestra
  si está cargando o ya está cargado.
- **Alimentación desconectada**: informa que el equipo continúa usando la
  batería.
- Al subir y cruzar **85% mientras carga**: aviso informativo.
- Al bajar y cruzar **30% mientras descarga**: aviso de batería baja.
- Al bajar y cruzar **10% mientras descarga**: aviso crítico.

Los porcentajes se comprueban cada 10 segundos desde el módulo de batería de
Waybar. Cada aviso de umbral ocurre una vez por cruce: una actualización
repetida del mismo porcentaje no vuelve a notificar; puede volver a avisar si
se cruza de nuevo en otro ciclo de carga/descarga.

## Estado y diagnóstico

El script detecta la batería y el adaptador leyendo sus propiedades en
`/sys/class/power_supply`; no depende de que se llamen `BAT1` o `ACAD`. Guarda
la última lectura en
`$XDG_RUNTIME_DIR/hyprland-battery-notify.state` para comparar los cambios. La
primera ejecución solo establece una referencia y no emite avisos de eventos
anteriores.

Comprueba que el daemon de notificaciones está activo:

```sh
pgrep -a -x dunst
```

Si no aparece, puedes iniciarlo en la sesión actual con:

```sh
hyprctl dispatch exec dunst
```

Para probar el daemon directamente:

```sh
dunstify -u normal "Prueba de notificación" "Dunst está funcionando."
```

Si no se actualiza el porcentaje o el color, reinicia Waybar:

```sh
pkill -x waybar
hyprctl dispatch exec waybar
```

La configuración del módulo está en `dotfiles/.config/waybar/config.jsonc` y
el color de carga en `dotfiles/.config/waybar/style.css`. El inicio de Dunst
está en `dotfiles/.config/hypr/hyprland.conf`.
