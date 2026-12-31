# Dynamic Crosshairs

- **Autor:** spqrequa
- **Versión:** 1.4.0
- **Descripción:** Cargador de miras con biblioteca visual para PAYDAY 2.
- **Requisitos:** PAYDAY 2 (Steam) y SuperBLT

## Instalación
1. Instala SuperBLT si todavía no lo tienes.
2. Cierra PAYDAY 2.
3. En Steam: clic derecho en PAYDAY 2 > Administrar > Ver archivos locales.
4. Si tienes la versión anterior, borra la carpeta `mods/DynamicCrosshairsPD2`
   (tus ajustes se guardan en `mods/saves`, no en esa carpeta).
5. Extrae el ZIP y copia la carpeta `DynamicCrosshairsPD2` dentro de `mods`.
6. Comprueba que existe `PAYDAY 2/mods/DynamicCrosshairsPD2/mod.txt`
   (sin una segunda carpeta `DynamicCrosshairsPD2` en medio).

No cambies el nombre de la carpeta. No se reemplaza ningún archivo del juego.

## Uso
- **F9** abre y cierra la biblioteca (se puede cambiar en Opciones > Mod Keybinds).
  También hay un botón en Opciones > Mod Options > Dynamic Crosshairs.
- Clic en una mira para elegirla. Se cierra con F9, Esc o el botón Cerrar.
- La biblioteca tiene 229 miras de imagen y la clásica de líneas,
  en 8 páginas (botones Anterior y Siguiente).
- **Color y RGB** afectan a la clásica y a las de la segunda pagina en adelante; **Grosor** solo a la clásica. **Tamaño** también escala
  las imágenes (8 = 256 px al 50 %, las pequeñas al 100 %).

La mira solo se ve con un arma en las manos y sin apuntar. Se oculta al cambiar de arma,
golpear cuerpo a cuerpo, lanzar, interactuar o desplegar equipo, y sin máscara.

Los ajustes se guardan en `mods/saves/custom_crosshairs_pd2.json`.

`assets/` contiene tus PNG originales y su copia `.texture` (DDS sin comprimir, mismos
píxeles), que es la que carga el juego.

## Lista de pruebas
1. F9 abre y cierra la biblioteca, en el menú principal y en partida.
2. Se ven las 229 miras con su transparencia.
3. Elegir una mira la cambia en partida y sigue elegida al reiniciar.
4. La mira desaparece al apuntar y al cambiar o guardar el arma.
5. Desactivar y activar la mira funciona.

Si algo falla, revisa el archivo más reciente de `PAYDAY 2/mods/logs/`
y busca `Dynamic Crosshairs`.

## Imágenes

Haz click en el link para ver la galería de imágenes. [```GALERÍA DE IMÁGENES```](https://github.com/spqrequa/CustomCrosshairs-PD2/images)

