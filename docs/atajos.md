# Atajos de teclado

`SUPER` (la tecla Windows) es el modificador principal.

| Atajo | Acción |
|---|---|
| `SUPER+Enter` | Abrir Kitty |
| `SUPER+D` | Launcher de aplicaciones Rofi |
| `SUPER+M` o `SUPER+SHIFT+E` | Menú de energía Rofi |
| `SUPER+Q` | Cerrar ventana activa |
| `SUPER+F` | Alternar pantalla completa |
| `SUPER+X` | Bloquear manualmente con Hyprlock |
| `SUPER+SHIFT+C` | Recargar configuración de Hyprland |
| `SUPER+SHIFT+R` | Recargar Hyprland y elegir/aplicar un fondo aleatorio |
| `SUPER+SHIFT+S` | Selección de captura con Flameshot |
| `SUPER+SHIFT+Space` | Alternar ventana flotante |
| `SUPER+H/J/K/L` o flechas | Enfocar ventana en esa dirección |
| `SUPER+SHIFT+H/J/K/L` o flechas | Mover ventana en esa dirección |
| `SUPER+1`…`SUPER+9` | Ir al escritorio 1…9 |
| `SUPER+0` | Ir al escritorio 10 |
| `SUPER+SHIFT+1`…`SUPER+SHIFT+9` | Mover ventana al escritorio 1…9 |
| `SUPER+SHIFT+0` | Mover ventana al escritorio 10 |
| `SUPER+R`, luego `H/J/K/L` o flechas | Redimensionar; `Enter` o `Escape` sale del modo |
| `SUPER+Tab` / `SUPER+SHIFT+Tab` | Siguiente/anterior ventana del grupo |
| `SUPER+S` | Alternar agrupación de ventanas |
| `SUPER+ALT+H/J/K/L` | Meter la ventana enfocada en el grupo hacia izquierda/abajo/arriba/derecha |
| `SUPER+Space` | Cambiar entre inglés y español |
| `XF86AudioRaiseVolume/LowerVolume/Mute` | Volumen/mute con OSD breve de SwayOSD |
| `XF86MonBrightnessUp/Down` | Brillo con OSD: pasos 2% (0–19%), 5% (20–39%) y 10% (40–100%) |

Las ruedas de los indicadores de volumen y brillo de Waybar usan los mismos
controles. El brillo lo ajusta `brightnessctl`; SwayOSD muestra el porcentaje
actual sin volver a modificarlo. El OSD aparece abajo-centro con la duración fija
de SwayOSD 0.1.0-5. Dunst conserva las notificaciones generales y de batería.

El indicador `EN`/`ES` de Waybar muestra el idioma activo del teclado. Consulta
la [guía de Waybar](waybar.md) para detalles del indicador y su formato de
respaldo cuando el idioma reportado viene vacío.

Para agregar una aplicación recién abierta (por ejemplo, Zathura) a un grupo,
deja enfocada su ventana y pulsa `SUPER+ALT+H/J/K/L` según la dirección en la
que esté el grupo. `SUPER+S` sigue sirviendo para alternar la agrupación de la
ventana actual; `SUPER+Tab` y `SUPER+SHIFT+Tab` recorren las ventanas agrupadas.
