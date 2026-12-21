# Diseño: notificaciones y estado visual de batería

## Objetivo

En la sesión Hyprland de Debian, dar avisos claros al conectar y desconectar la
alimentación, avisar al alcanzar los umbrales solicitados y hacer que el estado
de carga sea evidente en Waybar. Conservar el estilo y las dependencias
disponibles del rice.

## Estado actual

- Waybar 0.12.0 ya muestra batería y acepta `on-update`; la documentación
  instalada no incluye el objeto `events` de versiones más recientes.
- `dunst` y `dunstify` están instalados. Dunst está inactivo y debe iniciarse
  dentro de Hyprland para que las notificaciones tengan un servidor.
- La batería aparece como `BAT1` y el adaptador como `ACAD` en el equipo actual.

## Diseño aprobado

### Arquitectura y flujo

1. Hyprland inicia Dunst con `exec-once`.
2. El módulo de batería de Waybar invoca un script corto mediante `on-update`
   cada 10 segundos.
3. El script lee estado, porcentaje y conexión del adaptador desde
   `/sys/class/power_supply`, detectando los nombres por sus propiedades y no
   suponiendo `BAT1`/`ACAD` como nombres universales.
4. Guarda el último estado en `$XDG_RUNTIME_DIR`, con protección frente a
   ejecuciones solapadas. En la primera ejecución inicializa la referencia sin
   emitir avisos históricos.
5. Para los eventos detectados, llama a `dunstify`. El script no mantiene un
   proceso ni añade una dependencia de Python o un servicio permanente.

### Política de notificaciones

- Alimentación conectada: aviso de conectado y estado de carga actual (cargando
  o ya cargada).
- Alimentación desconectada: aviso de desconectado y uso de batería.
- Al cruzar hacia arriba 85% mientras carga: aviso informativo.
- Al cruzar hacia abajo 30% mientras descarga: aviso de batería baja.
- Al cruzar hacia abajo 10% mientras descarga: aviso crítico.
- Cada umbral se notifica una vez por cruce; puede volver a avisarse si se
  cruza de nuevo en otro ciclo. No se generan avisos repetidos en cada
  actualización de Waybar.

### Apariencia

- Mantener el formato e iconos existentes de batería.
- Aplicar un color verde explícito al estado `.charging`, sin cambiar la
  distribución de Waybar ni los colores de descarga/advertencia existentes.

## Archivos previstos

- `dotfiles/.config/scripts/battery-notify.sh`: lectura de estado, detección de
  transiciones/umbrales y envío de avisos.
- `dotfiles/.config/hypr/hyprland.conf`: inicio de Dunst.
- `dotfiles/.config/waybar/config.jsonc`: intervalo y llamada `on-update`.
- `dotfiles/.config/waybar/style.css`: estado de carga verde.
- `docs/energia-e-inactividad.md` o una nueva guía de Waybar/batería: uso,
  umbrales y comportamiento de avisos.

## Pruebas y manejo de fallos

- Probar conexión/desconexión y cruces de umbral contra un árbol sysfs temporal
  y un ejecutable de notificaciones de prueba; comprobar también que cada
  cruce no se repita en actualizaciones consecutivas.
- Validar la sintaxis de shell y JSON, la configuración de Hyprland, la
  sincronización entre dotfiles activos y repo, y los enlaces documentales.
- Si falta la batería, el adaptador, `XDG_RUNTIME_DIR` o `dunstify`, salir sin
  bloquear Waybar ni escribir estado parcial. Dunst debe poder reiniciarse sin
  emitir avisos de cambios ocurridos mientras la sesión estaba cerrada.

## Fuera de alcance

- Suspender, bloquear o cambiar políticas de energía.
- Instalar paquetes o agregar repositorios.
- Cambiar el diseño general de Waybar o del tema de Dunst.
