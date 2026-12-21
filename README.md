# Hyprland rice para Debian 13

Configuración personal de Hyprland para Debian 13: atajos inspirados en i3,
Waybar con reloj y módulos de sistema, Rofi, Kitty, fondos aleatorios y bloqueo
manual. El contenido instalable está bajo [`dotfiles/`](dotfiles/); las guías
están en [`docs/`](docs/).

## Qué incluye

- Hyprland: atajos inspirados en i3, grupos de ventanas a los que puedes añadir
  nuevas ventanas, teclado `us,es` (Win+Espacio cambia idioma), Rofi, captura
  con Flameshot y recarga del fondo aleatorio.
- Waybar: espacios y ventana a la izquierda, fecha/hora y `EN`/`ES` centrados,
  y red, Bluetooth, RAM, brillo, audio, batería y bandeja a la derecha.
- Hypridle: apaga la pantalla tras 10 minutos de inactividad; no bloquea ni
  suspende automáticamente. `SUPER+X` bloquea manualmente con Hyprlock.
- Rofi: launcher de aplicaciones y menú de energía con sus temas activos.
- Kitty: terminal con paleta oscura.
- Selector de fondo que inicia Hyprpaper si hace falta y recupera una
  actualización IPC bloqueada.

## Instalación rápida

Consulta primero [`docs/instalacion.md`](docs/instalacion.md) y
[`docs/dependencias.md`](docs/dependencias.md). Haz una copia de las
configuraciones que ya tengas. Desde la raíz de este repositorio, copia los
archivos versionados con:

```sh
cp -a dotfiles/.config/. "$HOME/.config/"
```

El comando no borra archivos no versionados, pero reemplaza los archivos que
coinciden. Revisa las rutas absolutas `/home/car/...` en
`dotfiles/.config/hypr/hyprland.conf` si tu usuario o directorio personal es
distinto. Coloca tus fondos localmente en `~/images/wallpapers/`; las imágenes
no se incluyen en Git.

## Documentación

- [Instalación y restauración](docs/instalacion.md)
- [Atajos](docs/atajos.md)
- [Waybar e indicador de idioma](docs/waybar.md)
- [Batería y notificaciones](docs/bateria.md)
- [Inactividad, pantalla y bloqueo](docs/energia-e-inactividad.md)
- [Fondos](docs/fondos.md)
- [Dependencias y fuentes](docs/dependencias.md)

Los fondos y archivos personales no se suben. No se incluyen licencias de
fuentes ni temas de terceros; revisa sus condiciones antes de redistribuirlos.
