# Paquete `plantilla-typst-catedra-estadistica` — guía para escribir documentos

Guía para Claude. Explica cómo producir documentos de la Cátedra de Estadística (FCE-UNL) con el paquete `plantilla-typst-catedra-estadistica`.

## Reglas para Claude (obligatorias)

1. **Usar la semántica del paquete y limitarse a ella.** Cada pieza del documento se escribe con una plantilla o un componente de esta guía: actividades, incisos `+`, `solucion`, `defi`, `tabla`, gráficos, etc. Antes de escribir algo a mano, buscar acá el componente que corresponde. También vale combinar componentes existentes o usar sus parámetros.
2. **Nada de formato directo en los documentos.** Nada de `rgb(...)`, `text(fill: ...)`, `place(...)`, `set page`, `block(fill: ...)` ni `#let` de estilo. La única excepción es lo provisorio de la regla 3.
3. **Si algo no se puede expresar con el paquete, el documento se hace igual:**
   - **Resolverlo de la forma más simple**: primero combinando componentes existentes; si nada se acerca, con el mínimo formato directo, solo en esa parte.
   - **Marcar cada parte provisoria con `#pendiente([qué falta], propuesta: [...])`**, al lado de lo provisorio. La plantilla pone sola, al principio del PDF, un aviso para Jonatan Perren (mantenedor del paquete) con todos los pendientes, su propuesta y su página.
   - **En `propuesta:`, cómo debería llamarse y funcionar el componente**, para facilitarle el trabajo a Jonatan.
   - **No modificar el paquete.** Jonatan agrega lo que falta y vuelve a parametrizar el documento: reemplaza lo provisorio por el componente nuevo y quita los `pendiente`.
   - **Avisarle también al usuario**, en la respuesta, qué quedó provisorio.
4. **Excepción:** si quien lo pide es Jonatan Perren y pide explícitamente cambiar el paquete, se implementa en `src/`, se documenta en esta guía y se anota en `CHANGELOG.md`.

```typ
#import "@local/plantilla-typst-catedra-estadistica:0.1.0": *
#show: tp.with(asignatura: "ea", numero: 2, unidad: 2, titulo: [Regresión y asociación])
```

- **Fuente:** **Source Sans Pro** (viene incluida en typst.app; en local hay que instalarla. Es la versión anterior de Source Sans 3, con su nombre viejo).
- **Ejemplos:** en `ejemplos/` hay documentos de prueba. Se compilan con `typst compile --root . ejemplos/tp.typ`.
- **Para trabajar con IA:** pasarle siempre el repositorio de los materiales,
  <https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica>, que tiene los documentos reales y apunta a este paquete.
  En última instancia, la organización completa: <https://github.com/orgs/Catedra-de-Estadistica-FCE-UNL/repositories>.
  Los dos archivos que la IA necesita leer de este paquete son `GUIA.md` (esta guía) y `CLAUDE.md`.
- **Documentos reales:** están en el repo `catedra-estadistica`, en `typst/<Materia>/`. Son la mejor referencia de uso. La estructura replica la del Drive:
  - en la raíz: consignas AATD, `Modalidad de Cursado/` y el programa;
  - subcarpetas: `Actividades introductorias/`, `Cuadernos Interactivos de Estudio/` y `TP y Resoluciones/` (mismos nombres que en typst.app);
  - cada documento es una carpeta con su `main.typ`.

---

## 1. Asignaturas y paletas

`asignatura:` define:
- el nombre en encabezados;
- la carrera en el pie;
- el rótulo de `lectura[...]`;
- la paleta.

| clave | nombre | carrera (pie) | `lectura` | paleta |
|---|---|---|---|---|
| `"ea"` | Estadística para Administradores | Licenciatura en Administración | Lectura para decidir. | `azul-coral` |
| `"ei"` | Estadística I | Licenciatura en Economía | Lectura económica. | `verde-naranja` |
| `"ie"` | Inferencia Estadística | — | — | `fce` (azul FCE / naranja FHUC) |
| `"catedra"` | Cátedra de Estadística | — | — | `pizarra` (gris) |

Otras paletas registradas: `fce` y `pizarra-coral` (gris pizarra con acento coral, para presentaciones de la cátedra: `asignatura: ("catedra", (paleta: "pizarra-coral"))`).

- **Ajustar sin registrar:** `asignatura: ("ea", (nombre: "Estadística"))`.
- **Asignatura nueva:** agregarla en `src/asignaturas.typ`.
- **Paleta nueva:** agregarla en `src/paletas.typ` con `crear-paleta(primario:, acento:, ...)`. Los roles que no se indican se derivan solos.

**Roles de color**:

| rol | uso |
|---|---|
| `primario`, `acento` | color principal y de contraste |
| `tinta`, `secundario` | texto y texto atenuado |
| `primario-suave`, `acento-suave`, `neutro-suave` | fondos |
| `recurso(-suave)`, `lectura(-suave)`, `ok(-suave)` | recursos del aula, lecturas, resoluciones |
| `primario-claro`, `primario-medio`, `primario-oscuro` | variantes del primario |
| `linea`, `cebra`, `grilla` | filetes, filas alternas, grilla de gráficos |

**Acceso a los colores:**
- Los componentes que aceptan `color:` reciben un rol: `"primario"`, `"acento"`, `"neutro"`, `"recurso"`, `"lectura"`, `"ok"`.
- En los gráficos (`lineas`, `referencias`, `torta`, `histograma`, `caja-bigotes`), los colores se piden por rol con un texto: `color: "acento"`, `relleno: "primario-medio"`, `("Efectivo", 45, "lectura")`. Nunca `rgb(...)` ni `p.primario` en un documento.
- Solo para **dibujos propios** que no existen en el paquete (hoy, únicamente el tablero de Grano Litoral de los cuadernos U2 y U3 de EA): `#let p = colores("ea")` y luego `p.primario`.

---

## 2. Plantillas (una por documento, con `#show:`)

Versión con o sin soluciones (tp y examen): además del parámetro `resolucion:`, se puede forzar al compilar con
`typst compile --input resolucion=true main.typ` (o `false`). Así se generan los dos PDF sin editar el documento.

Parámetros comunes a todas:
- `version: auto`: muestra en el pie "Versión <mes> <año>" de la compilación. También acepta `"noviembre 2026"` o `none`.
- `guiones: true`: separación en sílabas al justificar. Con `false` se desactiva, como en TP2, TP3, U2 y U3.

### `cuaderno` — Cuaderno Interactivo de Estudio
```typ
#show: cuaderno.with(asignatura: "ea", unidad: 2, titulo: [Regresión y asociación: relacionar variables para decidir],
  formulas-con-unidad: true)   // numera las fórmulas "2-1", "2-2"...

Texto de introducción.
#resultados([Distinguir relaciones...], [Interpretar diagramas...])   // RA1, RA2...; numeros: (1, 2, 3, 8, 9) si no son correlativos
#hoja-de-ruta()                                                        // el contenido sigue en página nueva
#sec(none, [Sobre los ejemplos y la notación], min: 5, oculta: true)   // tramo inicial sin barra
#sec([¿Relación determinística o estadística?], min: 10, video: 4)<s-relacion>   // 2.1
```

- `sec(titulo, min:, video:, oculta:, ruta:)`: barra de sección más la línea "Tiempo estimado…". Se numera sola (unidad.n) y registra la sección en la hoja de ruta. `ruta:` permite otro título para la hoja. `sec(none, ...)` no lleva número; `sec("2.1", ...)` fuerza uno (forma anterior).
- `hoja-de-ruta()`: tabla automática con secciones, tiempos, páginas (con enlace) y total. **Nunca** se escriben los tiempos a mano. Hace el salto de página (`salto: false` para evitarlo): no se agrega `#pagebreak()`.
- Cierre de la unidad: `#ideas-clave([...], [...])`.

**Citar secciones y fórmulas.** Nunca se escriben a mano números de sección ni de fórmula: se etiqueta el elemento y se lo cita.
```typ
#sec([Medidas de posición], min: 10)<s-posicion>
#formula([Monto a precios constantes], $...$)<f-deflactar>
... con la fórmula @f-deflactar ...      → «con la fórmula (1-2)»
... (@s-posicion) ...                    → «(sección 1.9)»
... secciones @s-tablas[] y @s-graficos[] → «secciones 1.5 y 1.6» (sin la palabra «sección»)
```

### `tp` — Trabajo Práctico
```typ
#show: tp.with(asignatura: "ea", numero: 2, unidad: 2, titulo: [Regresión y asociación],
  resolucion: true,            // muestra las solucion[...] (versión con resoluciones)
  resoluciones: "verde")       // estilo de caja: "verde" (TP2, TP3) o "mostaza" (TP1)

#consignas[
  - Las actividades no se entregan...
  - #semaforo-ia(declaracion: [Si se usa IA, la entrega incluye...])
]
#aviso-resoluciones()          // solo aparece con resolucion: true
```

### `consigna` — actividades evaluativas (AATD u otras)
```typ
#show: consigna.with(asignatura: "ea", numero: 1, titulo: [Un tablero estadístico para decidir el 2027],
  ficha: (([Modalidad], [Grupal, 5 integrantes]), ([Unidades], [1, 2 y 3])))
#etapa([Etapa 1 · Entender los datos], ia: "ambar")
```

Parámetros opcionales: `sigla: "AATD"` y `nombre: [Actividad Aplicada para la Toma de Decisiones]`.

### `examen` — parciales y finales (semántica del paquete de parciales)
```typ
#show: examen.with(tipo: "parcial", asignatura: "ie", numero: 1, tema: 1, fecha: "24/09/2026",
  tribunal: "Perren, Santorrone, Tedesca", tiempo: "120 min", resolucion: false, comentarios: false)
```

| parámetro | valores |
|---|---|
| `tipo` | `"parcial"` o `"final"` |
| `condicion` | solo en finales: `"regular"` o `"libre"` |
| `recuperatorio` | `true` en parciales recuperatorios |
| `preambulo` | `auto` (consignas estándar FCE), `none` o contenido propio |
| `numeros` | `"punto"` para parciales viejos escritos con punto decimal en `$...$` |

### `presentacion` — diapositivas 16:9
```typ
#show: presentacion.with(asignatura: ("catedra", (paleta: "pizarra-coral")), titulo: [Uso elemental de Typst],
  subtitulo: [Cómo trabajamos los materiales en typst.app], sup: [Cátedra de Estadística · Guía para docentes])

== Contenido
#indice()                 // lista de secciones con enlaces
= Typst y la cátedra      // diapositiva de sección: número grande y lista de sus diapositivas
== ¿Qué es Typst?         // cada == empieza una diapositiva nueva
```

- La portada se arma sola. Parámetros: `titulo`, `subtitulo`, `sup` (rótulo superior), `autor` (al pie de la portada),
  `detalle` (texto del pie de las diapositivas; por defecto, el título) y `version`.
- La página mide 16 × 9 cm para que los componentes del paquete (`tener`, `caja`, `tabla`, `flujo`…) conserven su
  proporción; en pantalla completa se escala sola.
- Cada diapositiva tiene que entrar en una página: si algo desborda pasa a la página siguiente. Las capturas grandes
  llevan `alto:` (unos 5,6 cm si la diapositiva solo tiene título y captura).
- `=== Título` es un subtítulo dentro de una diapositiva.

### `documento` — modalidad, programas, protocolos, acuerdos, guías
```typ
#show: documento.with(asignatura: "catedra", titulo: [Protocolo de edición del aula virtual],
  subtitulo: [Para todas las asignaturas de la cátedra], sup: [Cátedra de Estadística · FCE-UNL])
```

| `portada:` | página y títulos | uso |
|---|---|---|
| `"sobria"` (por defecto) | rótulo, título y filete; 11 pt; pie con línea, versión y página; `=` con filete; viñetas • | protocolos, acuerdos |
| `"institucional"` | UNL / FCE / Departamento centrado; encabezado "detalle · FCE – UNL"; número de página; `=` de color | programas |
| `"banda"` | banda con recuadro de acento (`rotulo: [CURSADO]`); `=` como barra numerada | modalidad de cursado |
| `"numero"` | banda con número gigante (`rotulo: "3"`) | — |

- `detalle:` es el texto del encabezado de página.
- `numerar: auto` produce "1." y "1.1"; `none` deja los títulos sin número.
- `hoja: "ajustada"`: ancho A4 y alto según el contenido, para documentos de una sola hoja que no la llenan
  (cronogramas de consulta). Por defecto `"a4"`.
- En programas, `detalle: [Estadística – Lic. en Economía – Año lectivo 2027]`.

---

## 3. Actividades (tp y examen)

```typ
#actividad(titulo: [Capacitación y ventas], ra: (1, 2, 3), ia: "rojo", tiempo: [1 h])
#contexto(para: [¿Para qué se hace?])[Situación…  #sit("i")[Caso 1]]
+ Primer inciso.
  #solucion[Resolución del inciso a.]
+ Segundo inciso.
  + Sub-inciso (i).
6. Inciso que retoma la numeración en f) (útil si la lista se corta con una tabla)
#solucion[#inc[a] Resolución en prosa… #inc[b] …]
```

**Encabezado:**
- `actividad(...)` se numera sola. El enunciado puede ir a continuación, como en los TP, o como cuerpo `[...]`, como en los exámenes.
- Parámetros: `titulo`, `puntos` (examen), `tiempo`, `ra` (`(1, 2)` se muestra "RA1 · RA2"; también acepta contenido) e `ia`.
- `ia`: `"rojo"`, `"ambar-claro"`, `"ambar"`, `"verde-claro"`, `"verde"` (o 0–4). Agrega la franja "USO DE IA".

**Incisos:** siempre con `+`; nunca con letras a mano. En `tp` se muestran como a) en negrita de color; en `examen`, como letras a. de color.

**Soluciones y anotaciones:**
- `solucion[...]`: se muestra solo con `resolucion: true`. El título se arma solo: "RESOLUCIÓN POSIBLE · ACTIVIDAD n · INCISO b" en TP y "SOLUCIÓN …" en examen.
- `inc[a]`: rótulo de inciso dentro de una resolución en prosa. Tiene ancho fijo: con una insignia de verdadero/falso se escribe pegado, `#inc[a]#vf("F") Texto…`, y así las V y las F quedan alineadas.
- `comentario("Nombre")[...]`: nota interna; se muestra solo con `comentarios: true`.

**Otros componentes:**
- **Dentro de soluciones:** `conclusion[...]`, `evaluacion[...]`, `verdadero`, `falso`.
- **Enunciados:** `vof("a")[enunciado]` (sin letra se numera solo): renglón entre filetes finos con casillas V · F para marcar; y `vf("V")`.
- **Demostraciones:** `pasos(($...$, $...$), titulo: [...])` arma una tabla de pasos con la justificación en blanco; `just([...], [...])` produce la lista (1), (2).
- **Encuadre:** `consignas[...]`, `semaforo-ia(declaracion: auto | none | [...])`, `luces(n, radio: 4pt)` (las cinco luces, la del nivel encendida), `semaforo(n)` (una luz con el nombre), `tabla-ia()`.
- `etapa([Etapa 1 · Entender los datos], ia: "ambar")`: título de nivel 2 con las cinco luces a la derecha, sin el nombre del nivel (consignas de AATD).
- `escala-ia()`: la escala en una línea («Sin IA ●○○○○ … ○○○○● IA como copiloto»).

---

## 4. Componentes de contenido

**Cajas** (criterio de diseño: fondo suave sin bordes, o filete fino; nunca filete grueso a un costado ni pestañas; rótulo único en versalitas chicas dentro de la caja; sin íconos decorativos)
- `defi("Término")[...]`, `concepto("Título")[...]`, `ejemplo("Título")[...]`. `defi` y `concepto` son cajas de fondo suave; `ejemplo` va sin fondo, entre un filete de acento arriba y uno fino abajo (los gráficos quedan sobre blanco).
  - **La `defi` lleva solo la definición.** Los ejemplos, las propiedades y las consecuencias van en un párrafo a continuación (no se usa `ejemplos:`, que queda por compatibilidad).
  - **Si la definición es una fórmula, la `formula` va dentro de la `defi`** (se dibuja sobre blanco): `#defi("Varianza")[Es ...: #formula([Varianza], $...$)]`.
- `tener[...]`: opciones `titulo: [OTRO]`, `titulo: none`, `color: "primario"`, `partir: true` y `en-linea: true` (título en negrita en la misma línea). Un ejemplo va en su propio `ejemplo(...)` a continuación (`ejemplo:` queda por compatibilidad). `borde:` se acepta por compatibilidad, pero ya no dibuja nada.
- `caja(titulo, cuerpo, color:, partir:)`: base de las anteriores.
- `recuadro([Título])[...]`: fondo suave del color primario, con título.
- `pregunta("En la gestión")[¿...?]` y `argumentar("Contraejemplo")[...]`. La pregunta va sin caja (rótulo y texto grande); `argumentar`, en una caja de filete fino.
- `formula("Media", $overline(X) = ...$)`: se numera sola; `numero:` fuerza otro número; `caso:` indica cuándo se usa (`formula([Varianza], caso: [datos sin agrupar], $...$)`) y va en una segunda línea. Se etiqueta y se cita: `#formula(...)<f-media>` … `@f-media`.

**Procedimientos resueltos**
- `paso([Deflactar])[...]`: «Paso 1. Deflactar.»; se numeran solos y vuelven a 1 en cada `ejemplo`.
- `calculo([Primer cuartil], [$Q_1 = ...$], interpretacion: [...])`: una medida calculada con su interpretación debajo.
- `lote(2, 3, 3, 4, 1000)`: lote de datos en una línea centrada, con los números en formato castellano (1.000). `dec: 1` fija los decimales (2,0 y no 2); `rotulo: [Bono]` antepone el nombre del lote.
- `prop("Título")[Enunciado][($paso$, [justificación]), ...]`: proposición con demostración. Admite `cierre:`.
- `lectura[...]`: rótulo según la asignatura.
- `subsec[Título]`, `ttl[Título chico]`.
- `etiqueta[Todo el equipo]`, `circulo(3, color: "recurso")`, `destacar[texto]`.
- `enlace("url")[Texto]`: enlace destacado y centrado.
- `ficha(([rótulo], [valor]), ...)`, `kpi([VENTAS], [\$ 12,3 M], detalle: [...])`.
- `momento([1 · ANTES], [de cada clase], color: "acento")[...]`: una tarjeta. Para varias en fila, del mismo alto: `momentos(([1 · ANTES], [de cada clase], [...], "primario"), ([2 · DURANTE], [la clase], [...], "acento"))`.
- `parte[Series anuales]`: barra divisoria «PARTE A · SERIES ANUALES» dentro de una unidad (letras automáticas; `letra:` fuerza otra).
- `resultados(...)`, `ideas-clave(...)`.
- `pendiente([Qué falta], propuesta: [...])`: marca una parte provisoria (regla 3). Deja «PROVISORIO n» en el lugar y la plantilla agrega al principio del PDF el aviso para Jonatan Perren.

**Recursos del aula virtual**
- `video([Título], "url", dur: 4.5)[Descripción]`: `dur:` en minutos (número, se muestra «4,5 min» a la derecha del rótulo) o contenido libre (`[5 min]`).
- `recurso([Título], "url", etiqueta: ([AULA VIRTUAL], [MATERIAL]), dur: none)[Descripción]`. Con `none` en lugar de la url, muestra «Disponible en el aula virtual».
- `leer([Referencia], [Capítulo], "url")[Por qué leerlo]`.
- `reforzar(libro([Referencia], url: "url", ([1], [Qué leer], [1.2 a 1.4]), ...), libro(...))`: guía de lectura para reforzar la unidad; cada capítulo es (número, qué leer, secciones del cuaderno), y las secciones y el `url` son opcionales.

**Capturas de pantalla y pasos** (pensados para presentaciones y guías; sirven en cualquier plantilla)
- `captura(image("src/pantalla.png"), marcas: (...), recorte: (...), alto: 5cm)`: captura con zonas resaltadas y numeradas.
  - La imagen se pasa con `image(...)` desde el documento (la ruta es relativa al documento).
  - `marcas`: cada una es `(x, y, ancho, alto)` en proporción de la imagen completa (`(5%, 23%, 52%, 31%)`) y se numera sola.
    Un quinto elemento fija el número (`(5%, 58%, 21%, 21%, 1)` repite el ①; `none`, sin número).
    Forma larga para mover el número: `(x: 15%, y: 9%, ancho: 41%, alto: 90%, insignia: center + horizon)`.
  - `recorte: (x0, y0, x1, y1)` muestra solo esa parte; las marcas se siguen midiendo sobre la imagen completa.
  - `ancho:` o `alto:` (uno solo). Sin ninguno, ocupa el ancho disponible.
- `ventana(url: "servicios.unl.edu.ar/aulavirtual/fce")[...]`: ventana de navegador mínima (tres puntos y barra de dirección) alrededor de una captura o de una réplica de pantalla. `url: none` deja solo los puntos; `ancho:` (por defecto, 100 %).
- `portada-aula(unidad: [Unidad I], titulo: [Estadística descriptiva], recursos: ([Actividad Introductoria], ...))`: réplica de la portada de una unidad del aula virtual, en una ventana, con los colores de la asignatura.
- `leyenda([...], [...], desde: 1)`: lista con los mismos círculos numerados que las marcas.
- `columnas([...], [...], anchos: (3fr, 2fr), alinear: horizon)`: columnas lado a lado (captura y leyenda, dos capturas…).
- `boton[↓]`: botón de la interfaz dentro del texto.
- `flujo([Pull], ([Editar], [el documento]), [Push])`: pasos numerados con flechas; cada paso es contenido o (título, detalle).

**Conversaciones de Telegram y planillas** (manuales de los bots; sirven en cualquier plantilla)
- `chat(titulo: [Bot de profes], vos[/suspender], bot([¿En qué materia…?], botones: ([LA], [E1])), toque[LA], ...)`:
  conversación con un bot, en globos. `titulo: none` la deja sin barra (para continuar una conversación al lado);
  `ancho:`, `tam:` (8,8 pt) y `partir: true` para cortarla entre páginas.
  - `bot([texto], botones: (...))`: mensaje del bot. Cada elemento de `botones` es una fila: un botón o un arreglo de
    botones lado a lado: `botones: (([Hoy], [Mañana]), [Otro día])`.
  - `vos[...]`: lo que escribe quien usa el bot (a la derecha). `toque[Se corre]`: toca un botón (no es un mensaje).
  - `aclaracion[...]`: nota en cursiva en medio de la conversación.
  - El texto de los mensajes se escribe como siempre (`*negrita*`, `_cursiva_`, `\` para cortar la línea). Un botón que
    empieza con número y punto se escapa: `[1\. Armar el parcial]` (si no, Typst lo toma como lista numerada).
- `planilla(([Fecha], [Estado], [N° de clase]), ([16/03/2027], [Clase], [1]), ..., grises: (2,), marcar: (0,))`:
  réplica de una hoja de Google Sheets, con letras de columna y números de fila.
  - `grises`: columnas (desde 0) que se calculan solas. `marcar`: filas (desde 0, sin el encabezado) resaltadas con el
    acento, o pares `(fila, rol)`: `marcar: ((0, "acento"), (2, "ok"))`.
  - `desde`: número de la primera fila de datos (2). `letras: ("A", "D", "E")` para columnas salteadas, o
    `primera-letra: "C"`. `columnas:` (anchos), `tam:` (8 pt), `partir:`.
- `opcion[Clase]`: valor de una lista desplegable de Sheets dentro del texto o de una tabla.

**Tablas**

`tabla(encabezado, ..filas, ...)`
- Encabezado y filas son arreglos; `encabezado: none` deja la tabla sin encabezado.
- **Los números se pasan como números** y se formatean solos con coma decimal.
- Opciones:

| opción | efecto |
|---|---|
| `titulo:`, `fuente:`, `obs:` | título arriba; fuente y observación abajo |
| `columnas:` | arreglo de anchos o cantidad de columnas |
| `alinear:` | alineación de las columnas |
| `total: true` | última fila en negrita |
| `ancho: 100%` | ocupa el ancho completo |
| `partir: true` | permite cortar entre páginas |
| `tam: 9.5pt` | tamaño de letra |
| `filetes:` | filete bajo cada fila (auto: sí en sobria e institucional) |
| `cebra:` | filas alternas |
| `inset:` | relleno de las celdas |
| `destacar-primera: true` | primera columna con fondo suave y en color |

```typ
#tabla(([Plan], [2024], [2025]), ([Básico], 23.9, 25.8), ([Total], 69.2, 66.6),
  titulo: [Ingresos por plan (millones de \$)], fuente: [Empresa (datos ficticios).], total: true)
```

**Figuras y referencias**
- Cuadernos: `figura([Título], grafico, fuente: [...], obs: [...])`, con título centrado. `figura(none, ...)` sirve para centrar un gráfico sin título; `epigrafe: [...]` agrega un texto breve centrado debajo.
- TP: `grafico([Título], grafico, [Fuente], obs: [...])`, enmarcado con título a la izquierda.
- `fuente[...]` y `obs[...]` sueltos.

**Números**
- `num(x, dec: 2)` → "0,50" (el punto de miles va desde 5 cifras). `pct(12.5)` → "12,5 %". `precio(28050)` → "\$ 28.050".
- En `$...$` se escribe con coma (`0,15`).

**Matemática**
- `media`, `esp`, `var`, `ecm`, `sesgo`, `iid`.
- `Pos`, `Me`, `Mo`, `RIC`, `CV`.
- `dBin`, `dBernoulli`, `dPoisson`, `dExp`, `dGamma`, `dNormal`, `dF`.

---

## 5. Gráficos (Typst puro, a partir de datos)

Todos toman los colores de la paleta y calculan la escala si no se indica. `min:`, `max:` y `paso:` la fijan (en la caja y el bidireccional, `desde:` y `hasta:`). `ancho:` y `alto:` ajustan el tamaño; `xlab:` e `ylab:` son los rótulos de los ejes.

| función | datos y opciones |
|---|---|
| `barras(cats, serie1, serie2, leyenda: ([A], [B]), dec: 1, sufijo:, temporal:, ancho-barra:)` | barras verticales con ejes, simples o agrupadas; `temporal: true` cuando las series son períodos sucesivos (gradación del más claro al más oscuro) |
| `barras-h((("Situación", 61), ("Otro", 12)), max:, sufijo:)` | barras horizontales sin ejes |
| `barras-v((("1.er trim.", 38), ("2.º trim.", 52)), max:)` | columnas simples sin ejes |
| `bastones(valores, frecuencias)` | variable discreta |
| `histograma(bordes, frecuencias, densidad:, etiquetas:, relleno:, borde:, miles:, corte:)` | `bordes` tiene un elemento más que `frecuencias`; si no empieza en 0, corta el eje (hueco con dos barras oblicuas); `corte: false` lo evita |
| `lineas(etiquetas, serie1, (v: serie2, color: p.acento, grosor: 1.3pt, trazo: (paint: ..., dash: "dashed"), puntos: false), leyenda:, cada: 2, sombra: (i0, i1), grosor:, radio:, miles:, eje-y:)` | series de tiempo; `none` corta la línea |
| `referencias(((t, color), ...), linea: true)` | leyenda suelta |
| `dispersion(((x, y), ...), recta: (a, b), residuos:, cero:, xmin:, xmax:, xpaso:, ymin:, ymax:, ypaso:, radio:)` | dispersión y residuos; `residuos: true` dibuja el error de cada punto respecto de la recta |
| `caja-bigotes(min, q1, me, q3, max, atipicos: (), extremos: (), color-mediana:, rotulos:, eje:)` | diagrama de caja (○ alejado · × muy alejado; `referencias: true` agrega debajo qué es cada símbolo). `rotulos: true, eje: false`: diagrama ilustrativo con sus partes nombradas, incluido cada atípico |
| `particion((25, 25, 25, 25), cortes: ($Q_1$, $Me$, $Q_3$), extremos: ($x_((1))$, $x_((n))$))` | lote ordenado dividido en tramos (percentiles, cuartiles, deciles); `rotulos:` cambia el texto de los tramos |
| `torta((("Efectivo", 45), ("Débito", 30, color)), sufijo: " %")` | torta; el tercer elemento opcional es el color |
| `lorenz(p-acum, q-acum)` | curva de Lorenz |
| `bidireccional(cats, variaciones, xlab:)` | variaciones +/− |
| `normal(desde: -1.6, hasta: 1.6)` | curva normal con un tramo sombreado |

---

## 6. Criterios al escribir

- Una plantilla por documento.
- **Antes de escribir algo a mano**, buscar el componente: tablas con `tabla`, recuadros con `tener`/`recuadro`/`caja`, incisos con `+`, soluciones con `solucion`, gráficos con `graficos`.
- Números en tablas y gráficos como números, no como texto.
- Datos ficticios: indicarlo en la fuente.
- No repetir textos que ya ponen las plantillas: encabezado, pie, versión, consignas de examen, aviso de resoluciones.
- El único dibujo propio que queda (el tablero de Grano Litoral, en los cuadernos U2 y U3 de EA) está al comienzo de su documento con `#let p = colores(...)`. Se pueden editar ahí, pero **no se crean dibujos nuevos de este tipo**: se aplica la regla 3 (se resuelve de forma provisoria y se marca con `pendiente`).

## 7. Estructura del paquete

```
lib.typ              punto de entrada (reexporta todo)
src/paletas.typ      crear-paleta, paletas registradas, series
src/asignaturas.typ  registro de asignaturas, colores()
src/config.typ       estado del documento, tema(), num, pct, versión
src/ia.typ           semáforo de IA
src/bloques.typ      cajas, recursos, tablas, figuras, fichas, kpi, ideas clave
src/actividad.typ    actividad, solucion, incisos y elementos de evaluación
src/graficos.typ     gráficos
src/mate.typ         notación estadística
src/plantillas.typ   documento, cuaderno, tp, consigna, examen, sec, hoja-de-ruta
src/presentacion.typ presentacion, indice, captura, ventana, leyenda, columnas, boton, flujo
src/chat.typ         chat, bot, vos, toque, aclaracion, opcion, planilla
ejemplos/            documentos de prueba (excluidos del paquete)
```
