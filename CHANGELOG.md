# Cambios

Cada versión publicada en typst.app lleva un tag `vX.Y.Z` en este repo.
Al cambiar la versión hay que actualizar el import de los documentos (`@local/plantilla-typst-catedra-estadistica:X.Y.Z`).

## Sin publicar (se republica como 0.1.0)

Auditoría de los documentos: lo que se hacía con formato directo pasa al paquete.

- `histograma` con corte en el eje de la variable: el primer rectángulo queda separado del eje vertical, con las dos
  barras oblicuas en el hueco y el 0 en el origen, para que el corte se vea.
- `caja-bigotes`: los valores muy alejados se marcan con una cruz (antes, un círculo relleno). Nuevos `rotulos: true`
  (nombra Q1, Me, Q3, las colas y sus extremos, para ilustrar el diagrama) y `eje: false` (sin escala).
- `dispersion(..., residuos: true)`: une cada punto con la recta mediante un segmento vertical (el error $e_i$).
- Nuevo `particion(partes, cortes:, extremos:)`: barra del lote ordenado dividida en tramos, para ilustrar percentiles,
  cuartiles y deciles.
- Una `formula` dentro de una caja (por ejemplo, en una `defi`) se dibuja sobre blanco.

- Nuevos `chat(...)` con `bot`, `vos`, `toque` y `aclaracion` (conversación con un bot de Telegram, con teclados de
  botones), `planilla(...)` (réplica de una hoja de Google Sheets con columnas calculadas en gris y filas resaltadas) y
  `opcion[...]` (valor de un desplegable). Para el manual de los bots. Ejemplo: `ejemplos/manual.typ`.

- Nuevos `etapa([...], ia: "ambar")` (título con las cinco luces de IA a la derecha, sin el nombre del nivel) y `escala-ia()`
  («Sin IA ●○○○○ … ○○○○● IA como copiloto»).
- Semáforo de IA: las luces apagadas quedan al 40 % de opacidad, para que la encendida se distinga de un vistazo.
  `luces(n, radio:)` admite otro tamaño.
- `tabla-ia()` sin la columna con el nombre del color: las luces y qué permite cada nivel.
- Nuevos `momentos(...)` (tarjetas `momento` en fila, del mismo alto; `momento` admite `alto:`) y `parte[...]` (barra «PARTE A · …»).
- Nuevo `portada-aula(unidad:, titulo:, recursos:)`: réplica de la portada de una unidad del aula virtual.
- `figura(..., epigrafe: [...])`; `lote(..., dec:, rotulo:)`; `recurso(titulo, none, ...)` sin enlace.
- Los gráficos aceptan roles de color como texto (`"acento"`, `"primario-medio"`...) en `lineas`, `referencias`, `torta`, `histograma` y `caja-bigotes`.
- `tabla` sin encabezado ya no dibuja el filete de cierre.
- `inc` y `vf` con ancho fijo: las insignias V/F quedan alineadas en las resoluciones. `vf` toma el verde del rol `ok`.
- `recurso`, `video` y `leer`: más aire y tres niveles (rótulo con la duración a la derecha; título y descripción; acción como botón suave). `video` dice «Ver el video».
- Incisos de `tp`: a) en negrita del color primario, sin insignia de fondo.
- Número de página en el encabezado de los documentos: en negrita del color de acento, sin caja (las diapositivas lo conservan).
- `vof`: lista con filetes finos (letra en color, afirmación en cursiva y casillas V · F a la derecha para marcar), en lugar de una caja por afirmación.


**Rediseño visual**: se quitan los recursos gráficos que hacían ver los documentos como hechos con IA. La forma de usar
los componentes no cambia (los documentos no hay que tocarlos).

- Ninguna caja lleva filete grueso a la izquierda: `caja`, `defi`, `concepto`, `tener`, `recuadro`, `resultados`, `contexto`,
  `consignas`, `solucion` (verde), `aviso-resoluciones`, `reforzar`, `prop`, preámbulo de `examen` y bloques de código de
  `presentacion` pasan a fondo suave con esquinas apenas redondeadas.
- Sin pestañas: todas las cajas usan un único rótulo en versalitas chicas, dentro de la caja. `pestana` se mantiene por compatibilidad.
- `ejemplo`: sin fondo, entre un filete de acento arriba y uno fino abajo.
- `pregunta`: sin caja ni círculo con «?»; rótulo y texto grande. `argumentar`: caja de filete fino, sin «∴».
- `recurso`, `video` y `leer`: tarjeta de filete fino (rótulo, título, descripción y enlace subrayado), sin columna de color.
- Hoja de ruta sin marco ni pestaña: título y tabla con filetes finos.
- `ficha`: tarjetas grises con rótulo chico. `ideas-clave`: viñetas en lugar de flechas.
- Sin íconos decorativos (⏱, ⚠, ✓), sin cuadradito antes de los `==`, sin barritas de acento bajo los títulos de portada,
  viñetas • en lugar de ■, y rótulos de portada con espaciado normal entre letras.
- `tener(borde:)` se acepta, pero ya no dibuja nada.

Cambios anteriores, también sin publicar:


- Nuevo `ventana(url: ...)[...]`: ventana de navegador mínima alrededor de una captura o de una réplica de pantalla.
- Portada `banda` (cuadernos, modalidades): 0.75 em más de espacio entre la banda y el comienzo del texto.
- Se quita la plantilla `banner` (y `src/banner.typ`): los banners de las AATD ya no se hacen con Typst. El campo `banner` de las asignaturas se mantiene (lo usa la portada del cuaderno).
- `documento(..., hoja: "ajustada")`: la hoja mantiene el ancho A4 y toma el alto del contenido (cronogramas de consulta y otros documentos de una sola hoja). Por defecto, `"a4"`.
- Nuevo `pendiente([qué falta], propuesta: [...])`: marca partes provisorias; todas las plantillas muestran al principio del PDF un aviso para Jonatan Perren con los pendientes. La regla 3 de la guía pasa a ser «el documento se hace igual y se marca lo provisorio».
- Nueva plantilla `presentacion` (diapositivas 16:9): portada, `=` diapositiva de sección, `==` diapositiva nueva, `indice()`.
- Nueva paleta `pizarra-coral` (gris pizarra con acento coral), pensada para presentaciones de la cátedra.
- Nuevos componentes para explicar pantallas: `captura` (con recorte y zonas resaltadas numeradas), `leyenda`, `columnas`, `boton` y `flujo`.
- `GUIA.md` y `CLAUDE.md`: recomendación de pasarle a la IA el repositorio `catedra-estadistica` (o la organización).
- Fuente: `Source Sans Pro` (la que trae typst.app) en lugar de `Source Sans 3`. Se republica como 0.1.0.
- `tp` y `examen`: `--input resolucion=true|false` al compilar fuerza la versión con o sin soluciones.
- Hoja de ruta: las secciones sin número (p. ej. el video introductorio) ya no muestran un `·`; más aire antes del tiempo total.
- `pregunta` y `argumentar`: la etiqueta queda centrada sobre el borde superior (la línea la atraviesa por la mitad, con hueco).
- Pestañas (`defi`, `concepto`, `caja`, `ejemplo`, `proposicion`): alineadas con el borde exterior del filete izquierdo.
- `formula`: nuevo parámetro `caso:` (p. ej. `caso: [datos sin agrupar]`), que se muestra en una segunda línea debajo del nombre.
- `sec`: el tiempo estimado queda pegado a la barra de la sección y con más espacio antes del contenido.
- Hoja de ruta: el espacio superior cuenta la pestaña que sobresale (ya no queda pegada al bloque anterior).
- Nuevos `reforzar` y `libro`: guía de lectura con uno o más libros, por capítulos (capítulo, qué leer, secciones del cuaderno) y enlace opcional.
- `sec` se numera sola (`sec([Título], min: 5)` → 1.1, 1.2...); `sec("1.1", ...)` sigue funcionando.
- Secciones y fórmulas se etiquetan y se citan: `#sec(...)<s-x>`, `#formula(...)<f-x>`, `@s-x` → «sección 1.9», `@f-x` → «(1-2)».
- `hoja-de-ruta` hace el salto de página (`salto: false` para evitarlo).
- Nuevos `paso`, `calculo` y `lote` para procedimientos resueltos y lotes de datos.
- `defi(..., ejemplos: [...])` y `tener(..., ejemplo: [...])`: ejemplos breves al pie.
- `barras(..., temporal: true)`: gradación del primario para series que son períodos sucesivos.
- `caja-bigotes` agrega solo las referencias de valores alejados y muy alejados (`referencias:`).

## 0.1.0 — 2026-11-30

Primera versión. El paquete se llama `plantilla-typst-catedra-estadistica` (antes `catedra`).

- Plantillas: `cuaderno`, `tp`, `consigna`, `examen`, `documento` (sobria, institucional, banda, número) y `banner`.
- Paletas por asignatura (EA azul-coral, EI verde-naranja, IE FCE, cátedra pizarra) con roles semánticos.
- Componentes de contenido, actividades con incisos `+` y soluciones condicionales (semántica del paquete de parciales).
- Gráficos a partir de datos: barras, bastones, histograma, líneas, dispersión, caja, torta, Lorenz, bidireccional, normal.
- Hoja de ruta y tiempos automáticos en los cuadernos.
