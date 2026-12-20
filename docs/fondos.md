# Fondos de pantalla

El selector `dotfiles/.config/scripts/random-wallpaper.sh` elige una imagen
aleatoria de `~/images/wallpapers/` al iniciar Hyprland y cada vez que se
recarga su configuración. Hyprpaper se inicia desde el selector si no está
ejecutándose. Si Hyprpaper 0.8.4 deja de responder al IPC al cambiar la imagen,
el selector lo reinicia y reintenta una vez.

Comandos útiles desde una sesión Hyprland:

```sh
# Recargar Hyprland; el selector vuelve a elegir un fondo
hyprctl reload

# Elegir un fondo aleatorio manualmente
~/.config/scripts/random-wallpaper.sh

# Consultar el fondo activo
hyprctl hyprpaper listactive

# Aplicar una imagen concreta (Hyprpaper debe estar activo)
hyprctl hyprpaper wallpaper ',/ruta/a/imagen.jpg,cover'
```

El atajo `SUPER+SHIFT+R` recarga Hyprland y cambia el fondo. La colección no se
guarda en el repositorio; agrega tus imágenes localmente a `~/images/wallpapers/`.
Se omiten archivos WebP porque bloquean el IPC de la versión de Hyprpaper usada
por este rice.
