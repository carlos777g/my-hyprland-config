# Instalación y restauración

## Requisitos

La configuración está preparada para Debian 13 con una sesión Hyprland sobre
Wayland. Revisa [dependencias](dependencias.md) y asegúrate de tener instalados
los comandos que usas antes de iniciar sesión.

## Aplicar los dotfiles

1. Guarda una copia de los directorios de configuración existentes que vayas a
   reemplazar (`hypr`, `waybar`, `rofi` y `kitty`).
2. Clona este repositorio y entra en su directorio raíz.
3. Si tu usuario no es `car`, reemplaza las rutas `/home/car` en
   `dotfiles/.config/hypr/hyprland.conf` por tu directorio personal.
4. Copia los dotfiles:

   ```sh
   cp -a dotfiles/.config/. "$HOME/.config/"
   ```

5. Asegura el permiso ejecutable del selector, por si el sistema de archivos o
   la herramienta de copia no lo preservó:

   ```sh
   chmod +x "$HOME/.config/scripts/random-wallpaper.sh"
   ```

6. Coloca tus fondos en `~/images/wallpapers/` y verifica que Hyprland,
   Waybar, Rofi y las fuentes descritas en las dependencias estén disponibles.
7. Recarga Hyprland con `hyprctl reload` o `SUPER+SHIFT+R`.
8. Si aplicaste cambios a Hypridle sin cerrar sesión, reinicia su proceso:

   ```sh
   pkill -x hypridle
   hyprctl dispatch exec hypridle
   ```

La copia conserva los archivos ajenos a este rice; solo sobrescribe las rutas
que coincidan. No se proporciona un desinstalador porque la restauración debe
partir de la copia de seguridad personal.

## Archivos versionados

- `dotfiles/.config/hypr/`: configuración de Hyprland, Hypridle y Hyprlock.
- `dotfiles/.config/waybar/`: módulos y estilo de la barra.
- `dotfiles/.config/rofi/`: configuración global y temas usados por los dos
  launchers activos.
- `dotfiles/.config/kitty/`: configuración de la terminal.
- `dotfiles/.config/scripts/`: selector de fondos.

No se versionan fondos, cachés, logs ni copias de seguridad. Las imágenes
personales de Rofi tampoco son necesarias para los temas activos seleccionados.
