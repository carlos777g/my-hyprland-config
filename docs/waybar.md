# Waybar

El idioma del teclado se muestra en el centro de la barra junto al reloj. El
módulo `hyprland/language` observa `keyd-virtual-keyboard`; sus formatos
`format-en` y `format-es` muestran `EN` y `ES` respectivamente.

En Waybar 0.12, al volver al layout inglés el módulo puede recibir una
descripción vacía aunque el teclado ya esté en inglés. La entrada `format-`
define `EN` como respaldo para ese caso y evita que desaparezca el indicador.
El formato principal debe seguir siendo `{}`: usar `{short}` en este módulo
puede hacer que Waybar lo desactive con el error `argument not found`.

La configuración está en `dotfiles/.config/waybar/config.jsonc`. Después de
editarla, reinicia Waybar para aplicar los cambios:

```sh
pkill -x waybar
hyprctl dispatch exec waybar
```

Si no aparece el indicador, revisa el log de Waybar buscando `Disabling module
"hyprland/language"` y `argument not found`.
