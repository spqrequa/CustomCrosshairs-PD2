# Dynamic Crosshairs

Un cargador de miras para PAYDAY 2 con una biblioteca visual para elegir la que quieras.

- **Autor:** spqrequa
- **Versión:** 1.4.0
- **Necesitas:** PAYDAY 2 en Steam y SuperBLT

## Qué es esto

Basicamente, una biblioteca de miras. Abres con F9, ves las 229 miras de imagen
más la clásica de líneas, haces clic en la que te guste y ya está. La mira solo
sale cuando llevas un arma en las manos y no estás apuntando. Si cambias de arma,
haces melee, lanzas algo, interactuas, despliegas equipo o vas sin máscara, se
oculta sola. Así no molesta.

## Instalación

1. Instala SuperBLT si no lo tienes ya.
2. Cierra PAYDAY 2.
3. En Steam: clic derecho en PAYDAY 2 > Administrar > Ver archivos locales.
4. Si tenías una versión anterior, borra la carpeta `mods/DynamicCrosshairsPD2`.
   Tranquilo, tus ajustes están en `mods/saves`, no se pierden.
5. Descomprime el ZIP y copia la carpeta `DynamicCrosshairsPD2` dentro de `mods`.
6. Comprueba que existe `PAYDAY 2/mods/DynamicCrosshairsPD2/mod.txt`
   (sin otra carpeta `DynamicCrosshairsPD2` dentro, que es un error típico).

No hay que renombrar nada y no se toca ningún archivo del juego.

## Cómo se usa

- **F9** abre y cierra la biblioteca. Se puede cambiar en Opciones > Mod Keybinds.
- También hay un botón en Opciones > Mod Options > Dynamic Crosshairs.
- Clic en una mira para elegirla. Se cierra con F9, Esc o el botón Cerrar.
- Hay 8 páginas, con botones Anterior y Siguiente.
- **Color y RGB** afectan a la clásica y a las imágenes desde la página 2 en adelante.
- **Grosor** solo afecta a la clásica.
- **Tamaño** escala también las imágenes (8 = 256 px al 50 %, las pequeñas al 100 %).

Los ajustes se guardan en `mods/saves/custom_crosshairs_pd2.json`.

## De dónde salen las miras

La gran mayoría de las miras de imagen son del pack gratuito de Kenney:
https://kenney.nl/assets/crosshair-pack

Gracias a Kenney por publicarlo. Las primeras 29 imágenes son mías y conservan su
color original; el resto se tiñen con el color que elijas.

## Cómo está organizado

- `lua/core.lua` -> datos y ajustes compartidos
- `lua/hudmanager.lua` -> dibuja la mira y decide cuándo se ve
- `lua/library.lua` -> la biblioteca clicable
- `lua/menu.lua` -> menú de Opciones
- `lua/keybind.lua` -> la tecla F9
- `assets/` -> PNG originales y su `.texture` (DDS sin comprimir)
- `loc/` -> textos en inglés y español
- `menu/options.json` -> definición del menú

## Si algo falla

Mira el archivo más reciente de `PAYDAY 2/mods/logs/` y busca `Dynamic Crosshairs`.
Ahí suele estar el error.

## Notas

Este mod lo hice yo. Si algo no funciona, avísame y lo miro.
