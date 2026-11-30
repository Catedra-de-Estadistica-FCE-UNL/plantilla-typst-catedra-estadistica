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

// Pestaña sólida pegada al bloque siguiente.
#let pestana(c, t) = block(sticky: true, below: 0pt, above: 0pt,
  box(fill: c, inset: (x: 6pt, y: 3pt), text(fill: white, weight: "bold", size: 8pt, t)))

// Caja con pestaña superior y filete izquierdo. Base de defi, concepto y ejemplo.
#let caja(titulo, cuerpo, color: "primario", partir: false) = context {
  let (c, s) = rol(tema(), color)
  block(breakable: partir, above: 9pt, below: 9pt, width: 100%)[
    #if titulo != none { pestana(c, titulo) }
    #block(fill: s, stroke: (left: 3pt + c), inset: if partir { 10pt } else { 9pt }, width: 100%, above: 0pt, breakable: partir, cuerpo)
  ]
}

#let defi(titulo, cuerpo) = caja([DEFINICIÓN · #titulo], cuerpo)
#let concepto(titulo, cuerpo) = caja(upper(titulo), cuerpo)
#let ejemplo(titulo, cuerpo) = context block(above: 10pt, below: 10pt, width: 100%)[
  #pestana(tema().acento)[EJEMPLO · #titulo]
  #block(fill: tema().acento-suave, stroke: (left: 3pt + tema().acento), inset: 10pt, width: 100%, above: 0pt, breakable: true, cuerpo)
]

// Nota con título en negrita dentro de la caja ("Para tener en cuenta").
//   titulo: none = sin título; en-linea: true = el título va en la misma línea que el texto.
#let tener(cuerpo, titulo: [PARA TENER EN CUENTA], color: "neutro", partir: false, en-linea: false, borde: 4pt) = context {
  let (c, s) = rol(tema(), color)
  block(breakable: partir, fill: s, stroke: (left: borde + c), inset: 10pt, width: 100%, above: 10pt, below: 10pt)[
    #if titulo != none {
      if en-linea [*#titulo* ] else [#text(weight: "bold", fill: c, size: 9.5pt, titulo) \ ]
    }
    #cuerpo
  ]
}

// Pregunta disparadora con etiqueta (p. ej. "En la gestión").
#let pregunta(etiqueta, cuerpo) = context {
  let p = tema()
  block(breakable: false, above: 8pt, below: 10pt, width: 100%)[
    #box(stroke: 1pt + p.acento, radius: 3pt, inset: (x: 10pt, top: 12pt, bottom: 9pt), width: 100%)[
      #grid(columns: (0.9cm, 1fr), column-gutter: 6pt, align: horizon,
        circle(radius: 0.38cm, fill: p.acento, align(center + horizon, text(fill: white, weight: "bold", size: 13pt)[?])),
        text(style: "italic", fill: p.primario, size: 11pt, cuerpo))]
    #place(top + left, dx: 40pt, dy: -5pt, box(fill: white, inset: (x: 4pt), text(size: 7.5pt, weight: "bold", fill: p.acento, upper(etiqueta))))
  ]
}

// Actividad de argumentación: argumentar("Debate")[...]
#let argumentar(formato, cuerpo) = context {
  let p = tema()
  block(breakable: false, above: 10pt, below: 10pt, width: 100%)[
    #box(stroke: 1pt + p.acento, radius: 3pt, inset: (x: 10pt, top: 11pt, bottom: 9pt), width: 100%)[
      #grid(columns: (0.9cm, 1fr), column-gutter: 6pt, align: (center + top, left + top),
        circle(radius: 0.36cm, fill: p.primario, align(center + horizon, text(fill: white, weight: "bold", size: 11pt)[∴])),
        cuerpo)]
    #place(top + left, dx: 40pt, dy: -5pt, box(fill: white, inset: (x: 4pt), text(size: 7.5pt, weight: "bold", fill: p.primario)[PARA ARGUMENTAR · #upper(formato)]))
  ]
}

// Fórmula destacada y numerada automáticamente: formula("Media aritmética", $...$)
#let contador-formula = counter("catedra-formula")
#let formula(nombre, ec, numero: auto) = context {
  let p = tema()
  contador-formula.step()
  let pre = cfg.get().at("prefijo-formulas", default: "")
  let n = if numero == auto { context [#pre#contador-formula.display()] } else { numero }
  block(breakable: false, above: 7pt, below: 7pt, width: 100%,
    box(fill: p.primario-suave, stroke: 0.8pt + p.primario-medio, radius: 6pt, inset: (x: 12pt, y: 9pt), width: 100%,
      grid(columns: (4.3cm, 1fr, 1.2cm), align: (left + horizon, center + horizon, right + horizon),
        { set par(justify: false); text(size: 8.5pt, weight: "bold", fill: p.primario, upper(nombre)) },
        math.equation(block: false, math.display(ec.body)),
        text(weight: "bold", fill: p.primario)[(#n)])))
}

// Proposición con demostración paso a paso:
//   prop("Título")[Enunciado][($paso_1$, [justificación]), ($paso_2$, [justificación])]
#let prop(titulo, enunciado, pasos, cierre: none) = context {
  let p = tema()
  let d(e) = if type(e) == content and e.func() == math.equation { block(above: 2pt, below: 2pt, { set align(left); math.equation(block: true, e.body) }) } else { e }
  block(breakable: false, above: 10pt, below: 10pt, width: 100%)[
    #pestana(p.primario)[PROPOSICIÓN · #titulo]
    #block(fill: p.primario-suave, stroke: (left: 3pt + p.primario), inset: 9pt, width: 100%, above: 0pt, below: 0pt, enunciado)
    #block(stroke: (left: 3pt + p.primario, bottom: 0.6pt + p.primario-medio, right: 0.6pt + p.primario-medio), inset: (x: 9pt, y: 7pt), width: 100%, above: 0pt)[
      #text(size: 8pt, weight: "bold", fill: p.acento)[DEMOSTRACIÓN]
      #v(-2pt)
      #table(columns: (1fr, 5.4cm), stroke: none, inset: (x: 4pt, y: 5pt), align: left + horizon,
        fill: (_, y) => if calc.odd(y) { p.neutro-suave } else { white },
        ..pasos.map(((e, j)) => (d(e), text(size: 9pt, fill: p.secundario, j))).flatten())
      #if cierre != none { v(-2pt); text(size: 9.6pt, cierre) }
    ]
  ]
}

#let lectura(cuerpo) = context [#text(fill: tema().acento, weight: "bold", cfg.get().asignatura.lectura) #cuerpo]

#let subsec(titulo) = context {
  let p = tema()
  block(above: 12pt, below: 6pt, breakable: false, sticky: true)[
    #box(width: 7pt, height: 7pt, fill: p.acento) #h(3pt) #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo)]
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

#let _recurso(color, rotulo, titulo, cuerpo, url, accion) = context {
  let (c, s) = rol(tema(), color)
  block(breakable: false, above: 10pt, below: 10pt, width: 100%,
    box(stroke: 0.8pt + c, radius: 3pt, width: 100%, clip: true,
      grid(columns: (2.2cm, 1fr), fill: (c, s), inset: ((x: 3pt, y: 8pt), (x: 10pt, y: 8pt)), align: (center + horizon, left + horizon),
        text(fill: white, weight: "bold", size: 7.5pt, rotulo),
        [#if titulo != none [#text(fill: c, weight: "bold", size: 11.5pt, titulo) \ ]
          #text(size: 10pt, cuerpo) \
          #link(url, text(fill: c, weight: "bold", size: 9pt, accion))])))
}

// recurso([Título], "https://...", etiqueta: ([AULA VIRTUAL], [MATERIAL DE LA UNIDAD]))[Descripción]
#let recurso(titulo, url, cuerpo, etiqueta: ([AULA VIRTUAL], [MATERIAL]), dur: none) = _recurso("recurso",
  [#etiqueta.at(0) #line(length: 70%, stroke: 0.6pt + white) #etiqueta.at(1) #if dur != none [#v(2pt) #text(size: 8.5pt)[#dur]]],
  titulo, cuerpo, url, [Ir al recurso →])

// video([Título], "https://...", dur: [5 min])[Descripción]
#let video(titulo, url, cuerpo, dur: none) = recurso(titulo, url, cuerpo, etiqueta: ([AULA VIRTUAL], [VIDEO]), dur: dur)

// leer([Autor (año). Libro.], [Capítulo 3], "https://...")[Por qué leerlo]
#let leer(referencia, capitulo, url, cuerpo) = _recurso("lectura", [PARA \ LEER \ MÁS], none,
  [#referencia \ #context text(fill: tema().lectura, weight: "bold", capitulo) \ #cuerpo], url, [Abrir la lectura →])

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
    ..if encabezado != none { (table.header(..encabezado.map(h => text(fill: white, weight: "bold", size: if c.estilo == "institucional" { tam } else { tam - 0.5pt }, celda(h)))),) },
    ..filas.enumerate().map(((i, r)) => r.enumerate().map(((j, x)) =>
      if destacar-primera and j == 0 { text(size: tam, fill: p.primario, weight: "bold", celda(x)) }
      else { text(size: tam, weight: if total and i == filas.len() - 1 { "bold" } else { "regular" }, celda(x)) })).flatten(),
    ..if not fil { (table.hline(stroke: 0.8pt + p.primario),) },
  )
  block(breakable: partir, above: 8pt, below: 8pt, width: 100%)[
    #if titulo != none { _titulo-tabla(titulo); v(-2pt) }
    #if ancho == auto { align(center, t) } else { align(center, block(width: ancho, t)) }
    #_pie(fuente, obs)
  ]
}

// Figura con título centrado arriba y fuente abajo (cuadernos).
#let figura(titulo, cuerpo, fuente: none, obs: none) = block(breakable: false, above: 8pt, below: 8pt, width: 100%)[
  #if titulo != none { _titulo-tabla(titulo); v(4pt) }
  #align(center, cuerpo)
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
  block(fill: p.primario-suave, stroke: (left: 4pt + p.acento), inset: 11pt, width: 100%, above: 10pt, below: 10pt)[
    #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo)     #cuerpo
  ]
}

// Resultados de aprendizaje: resultados([Reconocer...], [Definir...])  -> RA1, RA2...
//   numeros: números propios si no son 1, 2, 3...  (p. ej. numeros: (1, 2, 3, 8, 9))
#let resultados(..ras, titulo: [Resultados de aprendizaje], intro: [Al finalizar la unidad, se espera que sean capaces de:], prefijo: "RA", numeros: auto) = context {
  let p = tema()
  block(fill: p.primario-suave, stroke: (left: 4pt + p.acento), inset: 11pt, width: 100%, above: 10pt, below: 10pt)[
    #text(fill: p.primario, weight: "bold", size: 11.5pt, titulo) \
    #if intro != none { text(style: "italic", size: 9.5pt, intro) }
    #set text(size: 9.6pt)
    #grid(columns: (0.9cm, 1fr), row-gutter: 5pt,
      ..ras.pos().enumerate().map(((i, r)) => (text(fill: p.acento, weight: "bold")[#prefijo#(if numeros == auto { i + 1 } else { numeros.at(i) })], r)).flatten())
  ]
}

// Ficha de datos en tarjetas: ficha(([Modalidad], [Grupal]), ([Unidades], [1 y 2]))
#let ficha(..pares, columnas: auto) = context {
  let p = tema()
  let ps = pares.pos()
  grid(columns: if columnas == auto { (1fr,) * ps.len() } else { columnas }, gutter: 6pt,
    ..ps.map(((a, b)) => block(width: 100%, inset: 7pt, radius: 3pt, stroke: 0.6pt + p.acento)[
      #set text(9.5pt)
      #set par(justify: false)
      #text(fill: p.acento, weight: "bold", a) \ #b]))
}

// Tarjeta con encabezado de color (momentos de la clase, etapas, etc.).
#let momento(etiqueta, titulo, cuerpo, color: "primario") = context {
  let (c, s) = rol(tema(), color)
  box(stroke: 0.8pt + c, radius: 3pt, width: 100%, height: 100%, clip: true)[
    #block(fill: c, width: 100%, inset: (x: 8pt, y: 6pt), below: 0pt)[
      #text(fill: white, weight: "bold", size: 7.5pt, etiqueta) \
      #text(fill: white, weight: "bold", size: 12pt, titulo)]
    #block(fill: s, width: 100%, height: 1fr, inset: 9pt, above: 0pt, { set par(justify: false); set text(size: 9.8pt); cuerpo })
  ]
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
    #for i in ideas.pos() { grid(columns: (0.5cm, 1fr), text(fill: p.acento, weight: "bold")[→], i) }
  ]
}
