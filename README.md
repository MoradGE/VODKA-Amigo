# VODKA en un clic: GTA VI (Xbox Series S) en PC

Launcher de un clic para jugar a **tu propia copia** de GTA VI de Xbox Series en PC con
[VODKA](https://github.com/skuza-oss/vodka) v0.7.0 (GPL-3.0), ya configurado para una NVIDIA RTX.

## Cómo se usa

1. Descarga este repositorio (botón verde **Code → Download ZIP**) y descomprímelo donde tengas sitio
   (por ejemplo `C:\Juegos\VODKA-Amigo`). Necesitas unos **10 GB libres** para VODKA y la caché de shaders.
2. Doble clic en **`Jugar VODKA.cmd`**. Si Windows avisa de que el archivo viene de Internet,
   pulsa *Más información → Ejecutar de todas formas*.
3. La primera vez el launcher lo hace todo solo:
   - descarga VODKA y sus componentes (DirectX 12 Agility SDK, NVIDIA DLSS y Streamline, MFG Unlocker,
     AMD FSR, SDL3) de sus fuentes oficiales y comprueba la huella SHA-256 de cada uno;
   - te pide **la carpeta del juego** (la que tiene `game_scarlett_master.exe`); solo se pregunta una vez;
   - aplica el **perfil de NVIDIA** solo a `vodka.exe` (Windows pide permiso de administrador una vez;
     no cambia nada de otros juegos ni del sistema);
   - deja los ajustes listos y crea un acceso directo **"VODKA GTA VI (Series S)"** en el Escritorio;
   - **precompila los shaders** (unos 30-40 minutos, solo la primera vez) para que el juego no vaya a tirones;
   - abre el juego.
4. Las siguientes veces: doble clic en el acceso directo y a jugar.

No cierres la ventana negra mientras juegas: es la que mantiene VODKA abierto.

## Configuración incluida

| Ajuste | Valor |
|---|---|
| Consola | Xbox Series S |
| Resolución de salida | 2560x1440 |
| Tope de fps | 60 |
| Escalado | DLSS, calidad, preset M |
| Generación de frames | DLSS FG 2x |
| Texturas | ultra |
| Contenido descargable | Ultimate Edition y Vice City Pack activados |
| Controles | teclado y ratón incluidos (`launcher\bindings.ini`) |

Dentro del juego: **F10** abre los ajustes, **F9** muestra el rendimiento. Lo que cambies en F10 se guarda
y el launcher no lo vuelve a pisar.

## Opciones

Desde una consola en esta carpeta:

- `"Jugar VODKA.cmd" -ChangeGame`: volver a elegir la carpeta del juego.
- `"Jugar VODKA.cmd" -NoPlay`: prepararlo todo sin abrir el juego.
- `"Jugar VODKA.cmd" -SkipShaders`: no precompilar (el juego compila los shaders mientras juegas).

## Dónde queda todo

Todo va dentro de la carpeta `VODKA` junto a este archivo: el programa, las partidas (`VODKA\data`),
la caché de shaders (`VODKA\cache`) y los registros (`VODKA\logs\play.log`). Para desinstalar, borra
la carpeta y el acceso directo del Escritorio.

## Notas

- Necesitas tu propia copia del juego volcada de tu consola; aquí no hay ningún archivo del juego.
- Con 8 GB de VRAM la gráfica va justa a 1440p: si notas tirones largos, baja la resolución de salida
  editando `LARP_RESOLUTION` en `launcher\vodka-amigo.ps1` (por ejemplo `1920x1080`).
- Problemas conocidos de VODKA 0.7.0 en NVIDIA: alguna línea de color en el borde del agua y sombras
  lejanas algo menos definidas.
