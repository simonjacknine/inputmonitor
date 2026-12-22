# InputMonitor – Notas de versión

## [1.5.0] - 2026-12-22

### Added

- Abre /inputmonitor stats y pulsa Iniciar. Consulta el total de pulsaciones, la media por minuto, la duración media de cada pulsación y el tiempo de medición de cada dispositivo.
- Activa el mapa de calor del teclado para ver qué teclas usas más. La ventana de estadísticas también muestra tus tres combinaciones más frecuentes.
- Guarda hasta 20 resúmenes locales y compara dos sesiones en paralelo. Puedes borrar un resumen o eliminar todas las estadísticas.
- Usa /inputmonitor train para practicar atajos predefinidos o personalizados. El modo de práctica indica qué teclas faltan, cuáles son incorrectas y cuáles soltaste demasiado pronto.

### Important

- Las estadísticas están desactivadas por defecto. La medición sigue al cerrar la ventana y se pausa mientras escribes. Usa /inputmonitor stats stop para pausarla incluso en combate.
- Solo se conservan los resúmenes que decides guardar. La frecuencia de uso de las teclas y los nombres de los atajos permanecen en memoria durante la sesión actual.
- Los atajos del juego siguen activos mientras practicas. La ventana de práctica se cierra al entrar en combate.

## [1.4.0] - 2026-12-18

### Added

- Usa /inputmonitor profiles para crear o copiar perfiles y asignarlos a personajes y especializaciones. El perfil Default conserva tus ajustes actuales.
- Elige una plantilla para streaming, juego, depuración, JcJ o bandas. Los cambios automáticos de perfil se aplazan hasta el final del combate.
- Usa /inputmonitor visibility para mostrar los dispositivos activos, el último que usaste o un mando conectado. La primera entrada tras una pausa reactiva la pantalla.
- Establece reglas de visibilidad para el combate, las instancias, los campos de batalla, la entrada de texto, la ausencia y la inactividad.
- Abre /inputmonitor debug para consultar los últimos 10 segundos de entradas. Congela la cronología para revisar la duración de las pulsaciones, las acciones simultáneas, los motivos de filtrado y los ejes del mando.
- Puedes comprobar el mando en cada fotograma para detectar pulsaciones breves. Por encima de 40 FPS, esta opción consume más CPU.

### Important

- El diagnóstico solo funciona con la ventana abierta. Al activar un campo de texto, se borra la cronología y se pausa la captura. Cerrar la ventana borra los datos. La cronología nunca se guarda.

## [1.3.0] - 2026-12-16

### Added

- Filtra el texto y el historial por dispositivo. Puedes mostrar las teclas de movimiento, los clics de cámara y las direcciones de las palancas solo en el gráfico del dispositivo.
- Muestra todas las entradas, solo combinaciones o los modificadores pulsados junto con la tecla actual. Se conservan tus ajustes por defecto.
- Asigna nombres a las teclas y combinaciones. Muestra la tecla, el nombre o ambos. Las entradas distintas con el mismo nombre cuentan sus repeticiones por separado.
- Prueba en la vista previa un atajo al correr, Mayús con el botón 4 del ratón o Q seguido de E. Los ejemplos no se añaden al historial.

### Changed

- La opción «Mostrar combinaciones» está ahora en «Filtros de entrada». Abre la página con /inputmonitor filters.

## [1.2.1] - 2026-12-15

### Added

- Elige 3, 5, 8, 12 o 17 botones y oculta las filas adicionales bajo el ratón. La vista previa se adapta a tu selección. Los botones ocultos siguen apareciendo en el texto y el historial.
- InputMonitor ahora tiene un icono de WoW en la lista de accesorios.

### Changed

- La descripción de la entrada del ratón explica cuándo InputMonitor detecta la rueda mediante el zoom de la cámara.

## [1.2.0] - 2026-12-14

### Added

- Usa /inputmonitor preview para probar distribuciones, efectos y texto flotante. Los ejemplos no se guardan en el historial.
- Elige un teclado del 75 %, 65 %, 60 % o solo las teclas WASD. Selecciona tus propias teclas con /inputmonitor keys W A S D SPACE.
- Ajusta el tamaño de cada dispositivo del 50 al 200 % y elige su color de resaltado. Personaliza las etiquetas, los bordes y las esquinas redondeadas de las teclas.
- Agrupa los paneles, alínealos con la cuadrícula o introduce coordenadas exactas. Al desagruparlos, cada panel recupera su posición individual.
- Muestra el movimiento de las palancas y la presión de los gatillos si el juego proporciona los valores de los ejes.
- Activa un historial temporal de hasta 16 líneas con marcas de tiempo opcionales. Agrupa las repeticiones en una sola entrada como W × 4.

### Changed

- Elige la fuente, el contorno, la velocidad, los colores de los dispositivos y el número de carriles del texto flotante. Los giros de rueda detectados mediante el zoom incluyen las teclas modificadoras pulsadas.

### Fixed

- Abrir el chat cancela las combinaciones de teclas pendientes. Desconectar el mando ya no repite entradas ni activa combinaciones.
- Cambiar la distribución actualiza las etiquetas de las teclas pulsadas. Entrar en combate cancela la colocación y restablecer el complemento vuelve a mostrarlo.

## [1.1.5] - 2026-12-12

### Added

- En WoW Forever, consulta las novedades con /gazette. Selecciona la estrella junto a InputMonitor para suscribirte a Daily News.
- Filtra los cambios por tipo en Gazette 1.0.0. Al cambiar entre español, inglés, alemán y francés se conserva el estado de lectura.

## [1.1.4] - 2026-12-12

### Changed

- Cinco carriles separan las entradas rápidas y las combinaciones largas en las cuatro direcciones.

### Fixed

- Las vistas en la misma esquina del cursor se agrupan. Al restablecer las posiciones se recuperan las coordenadas predeterminadas.
- Cambiar de botón ya no genera combinaciones falsas. Los botones de Xbox y PlayStation ya no se superponen.

### Changed

- La detección de entradas se pausa al desactivar la vista de dispositivos y el texto flotante.

## [1.1.3] - 2026-12-11

### Fixed

- Los ajustes permanecen cerrados en combate. El texto se mantiene detrás de los menús de opciones y Escape.
- Se corrigieron los teclados ABNT2 brasileño, griego e hindi InScript. Vuelven a aparecer los textos de la rueda del ratón.

### Changed

- Los dispositivos desactivados dejan de registrar entradas. Se admiten datos incompletos del mando.

## [1.1.2] - 2026-12-09

### Changed

- El ZIP contiene la carpeta InputMonitor para extraerla directamente en Interface/AddOns.

## [1.1.1] - 2026-12-09

### Added

- InputMonitor ahora es compatible con Mists of Pandaria Classic 5.5.4.

### Fixed

- Los movimientos leves de la palanca cerca de la zona muerta ya no repiten el texto.

### Changed

- Las vistas visibles comparten la posición del cursor. Las vistas ocultas omiten los cálculos de posición.
