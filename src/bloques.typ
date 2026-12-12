#import "config.typ": cfg, tema, num

// ---------------------------------------------------------------------------
// Utilidades de color
// ---------------------------------------------------------------------------

// Par (color fuerte, fondo suave) para un rol: "primario", "acento", "neutro",
// "recurso", "lectura", "ok". También acepta un color directo.
#let rol(p, r) = {
  if type(r) == color { return (r, r.lighten(90%)) }
  if r == "neutro" { (p.secundario, p.neutro-suave) }
  else { (p.at(r), p.at(r + "-suave")) }
}

#let destacar(t) = context text(fill: tema().acento, weight: "bold", t)

// ---------------------------------------------------------------------------
// Cajas
// ---------------------------------------------------------------------------

// Rótulo de un bloque: versalitas chicas en el color del rol, oscurecido para que se lea sobre el fondo suave.
// Es el único estilo de rótulo de las cajas (sin pestañas ni filetes).
#let _rotulo(c, t) = { show linebreak: [ ]; text(fill: c.darken(12%), weight: "bold", size: 8.5pt, tracking: 0.4pt, upper(t)) }
#let _con-rotulo(c, t) = if t != none { block(sticky: true, above: 0pt, below: 5pt, _rotulo(c, t)) }
// Compatibilidad: antes era una pestaña sólida; ahora es el rótulo común.
#let pestana(c, t, filete: none) = _con-rotulo(c, t)

// Dentro de una caja de fondo suave: las fórmulas que van adentro (por ejemplo, en una defi) se dibujan sobre blanco.
#let _en-caja = state("catedra-en-caja", false)

// Caja de fondo suave con el rótulo adentro. Base de defi, concepto y tener.
#let caja(titulo, cuerpo, color: "primario", partir: false) = context {
  let (c, s) = rol(tema(), color)
  block(breakable: partir, fill: s, radius: 3pt, inset: (x: 12pt, y: 10pt), width: 100%, above: 10pt, below: 10pt)[
    #_con-rotulo(c, titulo)
    #_en-caja.update(true)
    #cuerpo
    #_en-caja.update(false)
  ]
}

// Ejemplos o ejemplo breve al pie de una caja (defi, tener).
#let _pie-ejemplos(rotulo, t) = if t != none { block(above: 0.65em, below: 0pt)[#emph(rotulo) #t] }

//   ejemplos: casos breves al pie: defi("Escala nominal", ejemplos: [estado civil; rubro])[...]
#let defi(titulo, cuerpo, ejemplos: none) = caja([Definición · #titulo], [#cuerpo#_pie-ejemplos([Ejemplos:], ejemplos)])
#let concepto(titulo, cuerpo) = caja(titulo, cuerpo)
#let contador-paso = counter("catedra-paso")
// Ejemplo: sin fondo (los gráficos y tablas quedan sobre blanco), entre un filete de acento arriba y uno fino abajo.
#let ejemplo(titulo, cuerpo) = context {
  let p = tema()
  block(above: 14pt, below: 14pt, width: 100%, breakable: true,
    stroke: (top: 1pt + p.acento, bottom: 0.5pt + p.acento.lighten(45%)), inset: (x: 0pt, top: 8pt, bottom: 10pt))[
    #contador-paso.update(0)
    #_con-rotulo(p.acento, [Ejemplo · #titulo])
    #cuerpo
  ]
}

// Nota con título en negrita dentro de la caja ("Para tener en cuenta").
//   titulo: none = sin título; en-linea: true = el título va en la misma línea que el texto.
//   ejemplo: ejemplo breve al pie, con el rótulo «Ejemplo.»
//   borde: se conserva por compatibilidad; ya no dibuja nada.
#let tener(cuerpo, titulo: [Para tener en cuenta], color: "neutro", partir: false, en-linea: false, borde: none, ejemplo: none) = context {
  let (c, s) = rol(tema(), color)
  block(breakable: partir, fill: s, radius: 3pt, inset: (x: 12pt, y: 10pt), width: 100%, above: 10pt, below: 10pt)[
    #if titulo != none {
      if en-linea [*#titulo* ] else { _con-rotulo(c, titulo) }
    }
    #cuerpo
    #_pie-ejemplos([Ejemplo.], ejemplo)
  ]
}

// Pregunta disparadora con etiqueta (p. ej. "En la gestión"): sin caja; la jerarquía la da el tamaño del texto.
#let pregunta(etiqueta, cuerpo) = context {
  let p = tema()
  block(breakable: false, above: 14pt, below: 14pt, width: 100%)[
    #_con-rotulo(p.acento, etiqueta)
    #block(above: 0pt, text(fill: p.primario, size: 12.5pt, weight: "medium", { set par(justify: false, leading: 0.5em); cuerpo }))
  ]
}

// Actividad de argumentación: argumentar("Debate")[...]
#let argumentar(formato, cuerpo) = context {
  let p = tema()
  block(breakable: false, stroke: 0.6pt + p.linea, radius: 3pt, inset: (x: 12pt, y: 10pt), width: 100%, above: 10pt, below: 10pt)[
    #_con-rotulo(p.primario, [Para argumentar · #formato])
    #cuerpo
  ]
}

// Fórmula destacada y numerada automáticamente: formula("Media aritmética", $...$)
//   caso: aclaración de cuándo se usa, en una segunda línea: formula([Varianza], caso: [datos sin agrupar], $...$)
//   Se puede etiquetar y citar: #formula(...)<f-media> ... «con la fórmula @f-media» → «con la fórmula (1-4)».
#let _numero-formula(n) = context [(#cfg.get().at("prefijo-formulas", default: "")#n)]
#let formula(nombre, ec, caso: none, numero: auto) = figure(kind: "catedra-formula", supplement: none, outlined: false,
  numbering: if numero == auto { _numero-formula } else { _ => [(#numero)] },
  context {
    let p = tema()
    let n = if numero == auto { _numero-formula(counter(figure.where(kind: "catedra-formula")).get().first()) } else [(#numero)]
    block(breakable: false, above: 7pt, below: 7pt, width: 100%,
      box(fill: if _en-caja.get() { white } else { p.primario-suave }, radius: 3pt, inset: (x: 12pt, y: 9pt), width: 100%,
        grid(columns: (4.3cm, 1fr, 1.2cm), align: (left + horizon, center + horizon, right + horizon),
          {
            set par(justify: false, leading: 0.5em)
            set text(fill: p.primario)
            text(size: 8.5pt, weight: "bold", tracking: 0.4pt, upper(nombre))
            if caso != none [\ #text(size: 8pt, fill: p.secundario, caso)]
          },
          math.equation(block: false, math.display(ec.body)),
          text(weight: "bold", fill: p.primario, n))))
  })

// Paso de un procedimiento resuelto; se numeran solos dentro de cada ejemplo.
//   paso([Deflactar])[Se expresan los montos...]  →  «Paso 1. Deflactar. Se expresan...»
#let paso(titulo, cuerpo) = block(above: 0.9em, below: 0.9em, width: 100%)[
  #contador-paso.step()
  #strong[Paso #context contador-paso.display(). #titulo.] #cuerpo
]

// Cálculo de una medida con su interpretación debajo.
//   calculo([Primer cuartil], [$Q_1 = x_((6)) = 5$ minutos.], interpretacion: [el 25 % ...])
#let calculo(titulo, cuerpo, interpretacion: none) = block(above: 0.9em, below: 0.9em, width: 100%)[
  #strong[#titulo.] #cuerpo
  #if interpretacion != none { block(above: 0.4em, below: 0pt)[#emph[Interpretación:] #interpretacion] }
]

// Lote de datos en una línea centrada, con los números en formato castellano.
//   lote(850, 900, 920, 1000, 4500)  →  850   900   920   1.000   4.500
//   dec: decimales fijos (lote(2.1, 2.0, dec: 1) → 2,1   2,0) · rotulo: nombre del lote delante (rotulo: [Bono])
#let lote(..valores, dec: none, rotulo: none) = align(center, block(above: 0.8em, below: 0.8em,
  [#if rotulo != none [*#rotulo:* #h(0.5em)]#valores.pos().map(val => box(num(val, dec: dec, desde: 4))).join(h(0.9em))]))

// Proposición con demostración paso a paso:
//   prop("Título")[Enunciado][($paso_1$, [justificación]), ($paso_2$, [justificación])]
#let prop(titulo, enunciado, pasos, cierre: none) = context {
  let p = tema()
  let d(expr) = if type(expr) == content and expr.func() == math.equation { block(above: 2pt, below: 2pt, { set align(left); math.equation(block: true, expr.body) }) } else { expr }
  block(breakable: false, above: 10pt, below: 10pt, width: 100%)[
    #block(fill: p.primario-suave, radius: (top: 3pt), inset: (x: 12pt, y: 10pt), width: 100%, above: 0pt, below: 0pt)[
      #_con-rotulo(p.primario, [Proposición · #titulo])
      #enunciado]
    #block(stroke: (x: 0.6pt + p.primario-suave.darken(4%), bottom: 0.6pt + p.primario-suave.darken(4%)), radius: (bottom: 3pt), inset: (x: 12pt, y: 8pt), width: 100%, above: 0pt)[
      #_con-rotulo(p.secundario, [Demostración])
      #v(-4pt)
      #table(columns: (1fr, 5.4cm), stroke: none, inset: (x: 4pt, y: 5pt), align: left + horizon,
        fill: (_, y) => if calc.odd(y) { p.neutro-suave } else { white },
        ..pasos.map(((expr, j)) => (d(expr), text(size: 9pt, fill: p.secundario, j))).flatten())
      #if cierre != none { v(-2pt); text(size: 9.6pt, cierre) }
    ]
  ]
}

#let lectura(cuerpo) = context [#text(fill: tema().acento, weight: "bold", cfg.get().asignatura.lectura) #cuerpo]

#let subsec(titulo) = context {
  let p = tema()
  block(above: 12pt, below: 6pt, breakable: false, sticky: true)[
    #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo)]
}

// Título chico en color primario (encabezado de una tabla o bloque).
#let ttl(t) = context block(above: 8pt, below: 4pt, text(fill: tema().primario, weight: "bold", size: 9.8pt, t))

// Chip de texto (p. ej. destinatarios en un protocolo).
#let etiqueta(t) = context {
  let p = tema()
  box(fill: p.neutro-suave, stroke: 0.5pt + p.acento, inset: (x: 5pt, y: 2.5pt), radius: 2pt, baseline: 2.5pt,
    text(size: 9pt, weight: "bold", fill: p.primario, t))
}

// Número en un círculo de color (rol o color directo).
#let circulo(n, color: "acento") = context {
  let (c, _) = rol(tema(), color)
  box(baseline: 3pt, circle(radius: 7pt, fill: c, align(center + horizon, text(fill: white, weight: "bold", size: 8.5pt)[#n])))
}

// Enlace destacado y centrado: enlace("https://...")[Programa vigente]
#let enlace(url, t) = context align(center, block(fill: tema().neutro-suave, inset: 10pt, radius: 4pt, link(url, t)))

// ---------------------------------------------------------------------------
// Recursos del aula virtual
// ---------------------------------------------------------------------------

// Tarjeta con filete fino del color del rol: rótulo, título, descripción y enlace.
// Tarjeta con filete fino del color del rol, en tres niveles:
//   arriba, el rótulo (y a la derecha un dato breve, como la duración);
//   en el medio, el título y la descripción;
//   abajo, la acción como botón suave del color del rol.
#let _recurso(color, rotulo, titulo, cuerpo, url, accion, dato: none) = context {
  let p = tema()
  let (c, s) = rol(p, color)
  let oscuro = c.darken(18%)
  let boton(t) = box(fill: s, radius: 3pt, inset: (x: 9pt, y: 4.5pt), text(fill: oscuro, weight: "bold", size: 9pt, t))
  block(breakable: false, above: 12pt, below: 12pt, width: 100%,
    stroke: 0.7pt + c.lighten(45%), radius: 5pt, inset: (x: 16pt, top: 12pt, bottom: 13pt))[
    #set par(justify: false, leading: 0.6em)
    #block(above: 0pt, below: 8pt, grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
      _rotulo(c, rotulo), if dato != none { text(size: 8.5pt, fill: p.secundario, dato) }))
    #if titulo != none { block(above: 0pt, below: 5pt, text(fill: oscuro, weight: "bold", size: 12pt, titulo)) }
    #block(above: 0pt, below: 11pt, text(size: 10pt, cuerpo))
    #if url == none { text(size: 9pt, fill: p.secundario)[Disponible en el aula virtual] } else { link(url, boton(accion)) }
  ]
}

// Duración de un video: número (4.5 → «4,5 min») o contenido libre ([4 min]).
#let _duracion(d) = if d == none { none } else if type(d) in (int, float) [#num(d) min] else { d }

// recurso([Título], "https://...", etiqueta: ([AULA VIRTUAL], [MATERIAL DE LA UNIDAD]))[Descripción]
//   url: none = sin enlace (muestra «Disponible en el aula virtual») · dur: duración, a la derecha del rótulo
#let recurso(titulo, url, cuerpo, etiqueta: ([AULA VIRTUAL], [MATERIAL]), dur: none) = _recurso("recurso",
  [#etiqueta.at(0) · #etiqueta.at(1)], titulo, cuerpo, url, [Ir al recurso], dato: _duracion(dur))

// video([Título], "https://...", dur: 5)[Descripción]   (dur: número de minutos o [5 min])
#let video(titulo, url, cuerpo, dur: none) = _recurso("recurso", [Aula virtual · Video], titulo, cuerpo, url, [Ver el video], dato: _duracion(dur))

// leer([Autor (año). Libro.], [Capítulo 3], "https://...")[Por qué leerlo]
#let leer(referencia, capitulo, url, cuerpo) = _recurso("lectura", [Para leer más], none,
  [#referencia \ #context text(fill: tema().lectura.darken(15%), weight: "bold", capitulo) \ #cuerpo], url, [Abrir la lectura])

// Libro para `reforzar`: referencia, enlace opcional y capítulos.
// Cada capítulo es (número, qué leer, secciones del cuaderno); las secciones pueden ser none.
//   libro([Lind, D. A. ... (2012). _Estadística aplicada..._ McGraw-Hill.], url: "https://...",
//     ([1], [Qué es la estadística...], [1.2 a 1.4]),
//     ([2], [Descripción de datos...], [1.5 y 1.6]))
#let libro(referencia, url: none, ..capitulos) = (referencia: referencia, url: url, capitulos: capitulos.pos())

// Guía de lectura para reforzar la unidad: reforzar(libro(...), libro(...))
#let reforzar(..libros, titulo: [Si necesitan reforzar los contenidos de la unidad]) = context {
  let p = tema()
  let (c, s) = rol(p, "lectura")
  let oscuro = c.darken(35%)
  let chico(t) = text(size: 7.5pt, weight: "bold", fill: p.secundario, upper(t))
  let ver-libro(l) = {
    block(above: 0pt, below: 0pt, width: 100%, text(size: 9.5pt, l.referencia))
    let caps = l.capitulos
    if caps.len() > 0 {
      let con-secciones = caps.any(cap => cap.at(2, default: none) != none)
      block(above: 8pt, below: 0pt, table(columns: (auto, 1fr, auto), stroke: none, inset: (x: 0pt, y: 5pt), column-gutter: 12pt,
        align: (left + top, left + top, right + top),
        table.header(chico[Capítulo], chico[Qué leer], if con-secciones { chico[En el cuaderno] }),
        table.hline(stroke: 0.6pt + c),
        ..caps.enumerate().map(((i, cap)) => {
          let fila = (text(weight: "bold", fill: oscuro, cap.at(0)), cap.at(1), { let sc = cap.at(2, default: none); if sc != none { text(fill: p.secundario, sc) } })
          if i < caps.len() - 1 { fila + (table.hline(stroke: 0.4pt + c.lighten(55%)),) } else { fila }
        }).flatten()))
    }
    if l.url != none {
      block(above: 6pt, below: 0pt, width: 100%, align(right, link(l.url, text(fill: oscuro, weight: "bold", size: 9pt, underline(offset: 2pt, stroke: 0.5pt)[Abrir el libro]))))
    }
  }
  block(breakable: false, fill: s, radius: 3pt, inset: (x: 12pt, top: 10pt, bottom: 11pt), width: 100%, above: 14pt, below: 10pt)[
    #set par(justify: false)
    #set text(size: 9.5pt)
    #_con-rotulo(c, [Para reforzar])
    #block(above: 0pt, below: 8pt, text(weight: "bold", size: 11pt, fill: oscuro, titulo))
    #libros.pos().map(ver-libro).join(block(above: 12pt, below: 12pt, line(length: 100%, stroke: 0.6pt + c.lighten(30%))))
  ]
}

// ---------------------------------------------------------------------------
// Tablas y figuras
// ---------------------------------------------------------------------------

#let fuente(s) = context text(size: 8.5pt, fill: tema().secundario)[#emph[Fuente:] #s]
#let obs(s) = context text(size: 8.5pt, fill: tema().secundario)[#emph[Observación:] #s]

#let _titulo-tabla(t) = context align(center, block(width: 92%, text(fill: tema().primario, weight: "bold", size: 9.8pt, t)))
#let _pie(f, o) = if f != none or o != none {
  pad(left: 1.2cm, top: -3pt)[#if f != none { fuente(f) }#if f != none and o != none [ \ ]#if o != none { obs(o) }]
}

// Tabla estadística. El primer argumento posicional es el encabezado; los demás, las filas.
// Los números (int/float) se formatean solos con coma decimal.
//   tabla(([Plan], [Ingresos]), ([Básico], 23.9), ([Total], 69.2), titulo: [...], fuente: [...], total: true)
#let tabla(
  encabezado, ..filas,
  titulo: none, fuente: none, obs: none,
  columnas: auto,     // auto | int | array de anchos
  alinear: auto,      // auto = primera columna a la izquierda, el resto centrado
  total: false,       // última fila en negrita
  ancho: auto,        // auto = ajustada al contenido; 100% = ancho completo
  tam: 9.5pt,
  partir: false,      // permitir que la tabla se corte entre páginas
  filetes: auto,      // filete bajo cada fila (auto: sí en documentos sobrios e institucionales)
  cebra: auto,        // filas alternas sombreadas (auto: sí, salvo con filetes en TP)
  inset: auto,
  destacar-primera: false, // primera columna con fondo suave y texto en color primario
) = context {
  let p = tema()
  let c = cfg.get()
  let fil = if filetes == auto { c.estilo in ("sobria", "institucional") } else { filetes }
  let ceb = if cebra == auto { true } else { cebra }
  let n = if encabezado == none { filas.pos().first().len() } else { encabezado.len() }
  let filas = filas.pos()
  let cols = if columnas == auto { if ancho == auto { (auto,) * n } else { (1fr,) * n } }
    else if type(columnas) == int { (auto,) * columnas } else { columnas }
  let al = if alinear == auto { (left + horizon,) + (center + horizon,) * (n - 1) } else { alinear }
  let celda(x) = if type(x) in (int, float) { num(x) } else { x }
  let t = table(
    columns: cols, align: al,
    inset: if inset == auto { if c.estilo in ("sobria", "institucional") { 7pt } else { (x: 7pt, y: 4.5pt) } } else { inset },
    stroke: if fil { (x, y) => if y > 0 or c.estilo == "sobria" { (bottom: 0.4pt + p.linea) } } else { none },
    fill: (x, y) => if y == 0 and encabezado != none { p.primario } else if destacar-primera and x == 0 { p.primario-suave } else if ceb and calc.even(y) { if c.estilo in ("sobria", "institucional") { p.neutro-suave } else { p.cebra } },
    ..if encabezado != none { (table.header(..encabezado.map(enc => text(fill: white, weight: "bold", size: if c.estilo == "institucional" { tam } else { tam - 0.5pt }, celda(enc)))),) },
    ..filas.enumerate().map(((i, r)) => r.enumerate().map(((j, x)) =>
      if destacar-primera and j == 0 { text(size: tam, fill: p.primario, weight: "bold", celda(x)) }
      else { text(size: tam, weight: if total and i == filas.len() - 1 { "bold" } else { "regular" }, celda(x)) })).flatten(),
    ..if not fil and encabezado != none { (table.hline(stroke: 0.8pt + p.primario),) },
  )
  block(breakable: partir, above: 8pt, below: 8pt, width: 100%)[
    #if titulo != none { _titulo-tabla(titulo); v(-2pt) }
    #if ancho == auto { align(center, t) } else { align(center, block(width: ancho, t)) }
    #_pie(fuente, obs)
  ]
}

// Figura con título centrado arriba y fuente abajo (cuadernos).
//   epigrafe: texto breve centrado debajo (p. ej. «Portada de la Unidad I en el aula virtual»)
#let figura(titulo, cuerpo, fuente: none, obs: none, epigrafe: none) = block(breakable: false, above: 8pt, below: 8pt, width: 100%)[
  #if titulo != none { _titulo-tabla(titulo); v(4pt) }
  #align(center, cuerpo)
  #if epigrafe != none { block(above: 5pt, below: 0pt, width: 100%, align(center, context text(size: 8.5pt, fill: tema().secundario, epigrafe))) }
  #_pie(fuente, obs)
]

// Gráfico enmarcado con título a la izquierda (trabajos prácticos).
#let grafico(titulo, cuerpo, fuente, obs: none) = context {
  let p = tema()
  block(breakable: false, stroke: 0.6pt + p.linea, radius: 3pt, fill: white, inset: 10pt, width: 100%, above: 8pt, below: 8pt)[
    #text(fill: p.primario, weight: "bold", size: 9.3pt, titulo)
    #v(4pt)
    #align(center, cuerpo)
    #v(2pt)
    #text(size: 8pt, fill: p.secundario)[#if obs != none [Observación: #obs ]#if fuente != none [Fuente: #fuente]]
  ]
}

// ---------------------------------------------------------------------------
// Bloques de presentación
// ---------------------------------------------------------------------------

// Recuadro destacado con título (fondo suave y filete de acento).
#let recuadro(titulo, cuerpo) = context {
  let p = tema()
  block(fill: p.primario-suave, radius: 3pt, inset: (x: 14pt, y: 12pt), width: 100%, above: 10pt, below: 10pt)[
    #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo) \
    #cuerpo
  ]
}

// Resultados de aprendizaje: resultados([Reconocer...], [Definir...])  -> RA1, RA2...
//   numeros: números propios si no son 1, 2, 3...  (p. ej. numeros: (1, 2, 3, 8, 9))
#let resultados(..ras, titulo: [Resultados de aprendizaje], intro: [Al finalizar la unidad, se espera que sean capaces de:], prefijo: "RA", numeros: auto) = context {
  let p = tema()
  block(fill: p.primario-suave, radius: 3pt, inset: (x: 14pt, y: 12pt), width: 100%, above: 10pt, below: 10pt)[
    #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo) \
    #if intro != none { text(style: "italic", size: 9.5pt, intro) }
    #set text(size: 9.6pt)
    #grid(columns: (0.9cm, 1fr), row-gutter: 5pt,
      ..ras.pos().enumerate().map(((i, r)) => (text(fill: p.primario, weight: "bold")[#prefijo#(if numeros == auto { i + 1 } else { numeros.at(i) })], r)).flatten())
  ]
}

// Ficha de datos en tarjetas: ficha(([Modalidad], [Grupal]), ([Unidades], [1 y 2]))
#let ficha(..pares, columnas: auto) = context {
  let p = tema()
  let ps = pares.pos()
  grid(columns: if columnas == auto { (1fr,) * ps.len() } else { columnas }, gutter: 6pt,
    ..ps.map(((a, b)) => block(width: 100%, inset: (x: 9pt, y: 7pt), radius: 3pt, fill: p.neutro-suave)[
      #set text(9.5pt)
      #set par(justify: false)
      #text(fill: p.secundario, size: 8pt, weight: "bold", tracking: 0.4pt, upper(a)) \ #text(weight: "bold", b)]))
}

// Tarjeta con encabezado de color (momentos de la clase, etapas, etc.).
//   alto: 100% llena el contenedor; auto se ajusta al contenido. Para varias en fila, usar `momentos`.
#let momento(etiqueta, titulo, cuerpo, color: "primario", alto: 100%) = context {
  let (c, s) = rol(tema(), color)
  box(stroke: 0.8pt + c, radius: 3pt, width: 100%, height: alto, clip: true)[
    #block(fill: c, width: 100%, inset: (x: 8pt, y: 6pt), below: 0pt)[
      #text(fill: white, weight: "bold", size: 7.5pt, etiqueta) \
      #text(fill: white, weight: "bold", size: 12pt, titulo)]
    #block(fill: s, width: 100%, height: if alto == auto { auto } else { 1fr }, inset: 9pt, above: 0pt, { set par(justify: false); set text(size: 9.8pt); cuerpo })
  ]
}

// Varias tarjetas `momento` en fila, todas del alto de la más alta:
//   momentos(([1 · ANTES], [de cada clase], [...], "primario"), ([2 · DURANTE], [la clase], [...], "acento"))
#let momentos(..ms, espacio: 8pt) = layout(disp => {
  let ms = ms.pos()
  let n = ms.len()
  let w = (disp.width - espacio * (n - 1)) / n
  let tarjeta(m, alto) = momento(m.at(0), m.at(1), m.at(2), color: m.at(3, default: "primario"), alto: alto)
  let altura = calc.max(..ms.map(m => measure(block(width: w, tarjeta(m, auto))).height))
  block(breakable: false, above: 10pt, below: 10pt,
    grid(columns: (1fr,) * n, column-gutter: espacio, ..ms.map(m => block(height: altura, tarjeta(m, 100%)))))
})

// Divisor de partes dentro de una unidad: parte[Series anuales]  →  barra «PARTE A · SERIES ANUALES»
//   letra: auto numera A, B, C...; none la omite.
#let _parte = counter("catedra-parte")
#let parte(titulo, letra: auto) = context {
  let p = tema()
  _parte.step()
  let l = if letra == auto { numbering("A", _parte.get().first() + 1) } else { letra }
  block(fill: p.primario, inset: (x: 12pt, y: 7pt), width: 100%, above: 14pt, below: 10pt, sticky: true, breakable: false,
    text(fill: white, weight: "bold", size: 12pt, upper[#if l != none [Parte #l · ]#titulo]))
}

// Indicador para tableros: kpi([Ventas], [\$ 12,3 M], detalle: [+4 % interanual])
#let kpi(etiqueta, valor, detalle: none) = context {
  let p = tema()
  box(width: 100%, stroke: 0.6pt + p.linea, radius: 4pt, inset: (x: 6pt, y: 5pt))[
    #set par(justify: false, leading: 0.4em)
    #text(size: 7pt, fill: p.secundario, etiqueta) \
    #text(size: 13pt, weight: "bold", fill: p.primario, valor)
    #if detalle != none [\ #text(size: 6.5pt, fill: p.secundario, detalle)]]
}

// Recuadro final "Ideas clave de la unidad": ideas-clave([Idea 1], [Idea 2], ...)
#let ideas-clave(..ideas, titulo: [Ideas clave de la unidad]) = context {
  let p = tema()
  block(breakable: false, fill: p.primario, inset: 14pt, width: 100%, above: 14pt)[
    #text(fill: white, weight: "bold", size: 13pt, titulo)
    #set text(fill: white, size: 10pt)
    #for i in ideas.pos() { block(above: 7pt, below: 0pt, grid(columns: (0.45cm, 1fr), text(fill: p.primario-claro)[•], i)) }
  ]
}

// ---------------------------------------------------------------------------
// Pendientes para el paquete
// ---------------------------------------------------------------------------

// Marca una parte del documento resuelta de forma provisoria porque el paquete no tiene lo necesario.
//   #pendiente([Línea de tiempo con hitos], propuesta: [linea-tiempo((fecha, hito), ...)])
// Deja una marca chica «provisorio n» en el lugar, y la plantilla muestra al principio del PDF un aviso
// para Jonatan Perren con todos los pendientes (qué falta, propuesta y página).
#let pendiente(falta, propuesta: none) = context {
  let n = query(selector(<catedra-pendiente>).before(here())).len() + 1
  [#metadata((falta: falta, propuesta: propuesta))<catedra-pendiente>]
  box(stroke: (paint: tema().acento, thickness: 0.6pt, dash: "dashed"), inset: (x: 3pt), outset: (y: 1.5pt), radius: 2pt,
    text(size: 7pt, weight: "bold", fill: tema().acento)[PROVISORIO #n])
}

// Aviso con los pendientes del documento. Lo ponen solas las plantillas al principio; no se usa a mano.
#let aviso-pendientes() = context {
  let ps = query(<catedra-pendiente>)
  if ps.len() == 0 { return }
  let p = tema()
  block(width: 100%, fill: p.acento-suave, stroke: (paint: p.acento, thickness: 0.8pt, dash: "dashed"), radius: 3pt, inset: 10pt, above: 6pt, below: 12pt, breakable: false)[
    #set par(justify: false)
    #text(weight: "bold", fill: p.acento)[PENDIENTE PARA EL PAQUETE · Jonatán] \
    #text(size: 0.9em)[Este documento tiene partes provisorias porque el paquete no tiene lo necesario.
      Hay que agregarlo al paquete y volver a parametrizar el documento (buscar las marcas «PROVISORIO n»).]
    #set text(size: 0.9em)
    #for (i, m) in ps.enumerate() {
      let val = m.value
      block(above: 6pt, below: 0pt)[*#(i + 1). #val.falta* #h(1fr) #text(fill: p.secundario)[pág. #counter(page).at(m.location()).first()]
        #if val.propuesta != none [\ #text(fill: p.secundario)[Propuesta:] #val.propuesta]]
    }
  ]
}
