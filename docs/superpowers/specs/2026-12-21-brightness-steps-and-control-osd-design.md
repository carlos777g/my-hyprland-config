# Diseño: pasos de brillo por tramos y OSD de controles

## Objetivo

Hacer que el brillo sea más preciso en niveles bajos y avance más rápido al
subir, y mostrar el nivel de volumen/brillo en un OSD breve que siga visible
durante pantalla completa. Reutilizar SwayOSD, ya instalado, para los controles
inmediatos; conservar Dunst para batería y otras notificaciones generales.

## Estado actual

- Hyprland controla volumen con `wpctl` en pasos de 2% y permite hasta 150%.
- El brillo usa `brightnessctl` con exponente 2 y paso de 2%; Waybar repite ese
  control al usar la rueda sobre el módulo de brillo.
- Waybar muestra el porcentaje entero de `amdgpu_bl0`.
- El módulo de volumen de Waybar cambia volumen en pasos de 2%.
- SwayOSD 0.1.0-5 está instalado. Dunst sigue en uso para avisos de batería.

## Diseño aprobado

### Brillo por tramos

El paso se decide a partir del porcentaje entero visible en Waybar antes de
cada acción. Se utiliza el mismo tramo al subir o bajar:

| Nivel actual visible | Paso |
|---|---:|
| 0–19% | 2 puntos porcentuales |
| 20–39% | 5 puntos porcentuales |
| 40–100% | 10 puntos porcentuales |

Por ejemplo, subir desde 19% aplica 2 puntos; la acción siguiente empieza ya
por encima de 20% y aplica 5. En 20% se aplica 5 y en 40% se aplica 10. Se
conserva el comportamiento de mínimo que ya usa `brightnessctl`.

Un helper común selecciona el paso usando la lectura del dispositivo
`amdgpu_bl0` y aplica el cambio con `brightnessctl`, conservando su
comportamiento actual de mínimo. Después solicita a `swayosd-client` un cambio
`+0` para mostrar el porcentaje sin ajustar el brillo por segunda vez. Se
invoca desde las teclas de brillo de Hyprland y el scroll-up/scroll-down de
Waybar. Se elimina el exponente global, porque no representa los umbrales
exactos del porcentaje visible.

### OSD de volumen y brillo

- Hyprland inicia un único `swayosd-server` al comenzar la sesión.
- Teclas de volumen/mute y scroll del módulo de audio usan `swayosd-client`;
  volumen conserva pasos de 2% y el límite actual de 150%.
- SwayOSD enseña el porcentaje y su barra redondeada del tema instalado,
  centrado horizontalmente y situado a un margen del 15% desde el borde
  inferior.
- Se usa la duración incorporada en la versión instalada `0.1.0-5`; esa versión
  no acepta duración configurable en su TOML ni en `swayosd-client`. El OSD se
  actualiza durante ajustes repetidos.
- El archivo `~/.config/swayosd/config.toml` (gestionado desde los dotfiles)
  configura margen inferior, porcentaje y volumen máximo. SwayOSD solo muestra
  el nivel después de que `brightnessctl` aplica el cambio.
- Dunst permanece sin cambios para los avisos de conexión y umbrales de
  batería.

## Archivos previstos

- `dotfiles/.config/scripts/brightness-step.sh`: cálculo del paso por nivel y
  llamada a SwayOSD.
- `dotfiles/.config/swayosd/config.toml`: preferencias del OSD.
- `dotfiles/.config/hypr/hyprland.conf`: inicio de SwayOSD y atajos de volumen,
  mute y brillo.
- `dotfiles/.config/waybar/config.jsonc`: acciones de scroll para los módulos
  de audio y brillo.
- `tests/test_brightness_step.sh`: límites, dirección, saturación y llamada al
  cliente con fixtures y ejecutable falso.
- `tests/test_control_osd.sh`: configuración/acciones de OSD.
- `docs/atajos.md`: documentar los tramos de brillo y el OSD.

## Verificación y fallos

- Probar ambos lados de los límites 20% y 40%, subida y bajada, nivel mínimo y
  máximo; ejecutar el helper con fixtures sin modificar el brillo real.
- Probar acciones de volumen y mute usando un cliente falso y validar los
  valores recibidos.
- Validar TOML contra los campos aceptados por SwayOSD 0.1.0-5, JSON, shell,
  Hyprland, sincronización con los archivos activos y revisar el OSD en sesión,
  incluida pantalla completa.
- Si el servidor SwayOSD no está disponible, el helper termina sin bloquear el
  escritorio ni afectar Dunst. La recuperación del OSD se verifica iniciando
  de nuevo el servidor de sesión.

## Fuera de alcance

- Instalar paquetes adicionales o añadir repositorios. SwayOSD ya fue instalado
  por la persona usuaria.
- Cambiar las notificaciones de batería de Dunst.
- Añadir atajos nuevos para reproductores, bloqueo de teclas u otros controles
  no existentes en la configuración actual.
- Crear un OSD propio o modificar el código de SwayOSD para posicionamiento
  horizontal personalizado.
