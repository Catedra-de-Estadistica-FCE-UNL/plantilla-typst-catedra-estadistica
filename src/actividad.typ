// Actividades, incisos, soluciones y elementos de evaluación.
// Semántica heredada del paquete de parciales (evaluaciones-typst):
//   - actividad(...)        encabezado numerado; el enunciado puede ir a continuación o como cuerpo
//   - incisos con `+`       a), b)... (la plantilla tp/examen define su aspecto)
//   - solucion[...]         solo aparece si la plantilla tiene resolucion: true
//   - comentario(nombre)[...] solo aparece si comentarios: true
#import "config.typ": cfg, tema
#import "ia.typ": franja-ia

#let contador-actividad = counter("catedra-actividad")
#let _inciso = state("catedra-inciso", ())
#let _nivel = state("catedra-nivel", 0)

#let _es-tp(c) = c.tipo in ("tp", "consigna", "cuaderno")

// Estilos de resolución.
#let estilos-resolucion = (
  verde: (color: rgb("#2e9e5b"), fondo: rgb("#f3f8f2"), marca: ""),
  mostaza: (color: rgb("#a8741a"), fondo: rgb("#fdf4e1"), marca: ""),
)
#let _res(c) = estilos-resolucion.at(c.resoluciones)

// Reglas de incisos para plantillas con actividades (las aplica tp y examen).
//   estilo "caja": a) en insignia de color (TP);  "letra": a. en color (examen)
#let reglas-incisos(estilo, p, doc) = {
  let caja = estilo == "caja"
  let num(..ns) = {
    let ns = ns.pos()
    let f = if ns.len() == 1 { numbering("a", ns.at(0)) } else if ns.len() == 2 { numbering("i", ns.at(1)) } else { str(ns.last()) }
    _inciso.update(ns)
    if caja and ns.len() == 1 {
      box(width: 0.85cm, align(left, box(fill: p.primario, radius: 3pt, inset: (x: 4pt, y: 2pt),
        text(fill: white, weight: "bold", size: 8.5pt, f + ")"))))
    } else if caja {
      box(width: 0.6cm, text(fill: p.primario, weight: "bold", f + ")"))
    } else {
      text(fill: p.acento, weight: "bold", f + ".")
    }
  }
  set enum(full: true, numbering: num, spacing: if caja { 6pt } else { auto },
    body-indent: if caja { 0pt } else { 0.5em }, indent: if caja { 0pt } else { 0.5em })
  show enum: it => { _nivel.update(x => x + 1); it; _nivel.update(x => x - 1) }
  doc
}

#let _chip(p, t) = box(fill: white, radius: 2pt, inset: (x: 5pt, y: 2pt), text(fill: p.primario, weight: "bold", size: 7.5pt, t))

#let _ra(ra) = if type(ra) == array { ra.map(r => "RA" + str(r)).join(" · ") } else if type(ra) == int { "RA" + str(ra) } else { ra }
#let _pts(n) = [#n #if n == 1 [pt.] else [pts.]]

// Actividad numerada automáticamente.
//   titulo : título (en tp/consigna va en la barra de color)
//   puntos : puntaje (examen)
//   tiempo : tiempo estimado, p. ej. "1 h"
//   ra     : resultados de aprendizaje: (1, 2, 3) o contenido libre
//   ia     : nivel del semáforo de IA: "rojo", "ambar-claro", "ambar", "verde-claro", "verde" (o 0-4)
// El cuerpo es opcional: #actividad(titulo: [...])[enunciado] o el enunciado a continuación.
#let actividad(titulo: none, puntos: none, tiempo: none, ra: none, ia: none, ..cuerpo) = context {
  let c = cfg.get()
  let p = c.asignatura.paleta
  let tp = _es-tp(c)
  let n = contador-actividad.get().first() + 1
  contador-actividad.step()

  if tp {
    let chips = ()
    if ra != none { chips.push(_chip(p, _ra(ra))) }
    if puntos != none { chips.push(_chip(p, _pts(puntos))) }
    if tiempo != none { chips.push(_chip(p, [≈ #tiempo])) }
    let barra = grid(columns: (2.4cm, 1fr), fill: (p.acento, p.primario), inset: ((x: 2pt, y: 8pt), (x: 10pt, y: 8pt)), align: horizon,
      align(center, text(fill: white, weight: "bold", size: 12pt)[Actividad #n]),
      grid(columns: (1fr,) + (auto,) * chips.len(), column-gutter: 5pt, align: horizon,
        text(fill: white, weight: "bold", size: 12pt, if titulo == none { [] } else { titulo }), ..chips))
    v(10pt)
    block(breakable: false, below: 8pt, sticky: true,
      if ia == none { barra } else { stack(dir: ttb, barra, franja-ia(ia)) })
  } else {
    block(above: 16pt, below: 8pt, sticky: true, breakable: false)[
      #text(fill: p.primario, weight: "bold", size: 11.5pt)[Actividad #n#if titulo != none [ · #titulo]]
      #if puntos != none {
        h(6pt)
        box(fill: p.acento-suave, radius: 2pt, inset: (x: 5pt, y: 2pt), text(fill: p.acento.darken(15%), weight: "bold", size: 8.5pt, _pts(puntos)))
      }
      #if tiempo != none { h(1fr); text(size: 8.5pt, fill: p.secundario)[≈ #tiempo] }
      #v(-5pt)
      #line(length: 100%, stroke: 0.6pt + p.primario-medio)
    ]
  }
  cuerpo.pos().join()
}

// Solución o resolución posible. Se oculta si la plantilla no tiene resolucion: true.
// Dentro de un inciso, el título indica el inciso; después de la lista, solo la actividad.
#let solucion(cuerpo) = context {
  let c = cfg.get()
  if not c.resolucion { return }
  let r = _res(c)
  let oscuro = r.color.darken(20%)
  let n = contador-actividad.get().first()
  let niv = _nivel.get()
  let ns = _inciso.get()
  let suf = if niv >= 1 and ns.len() >= 1 {
    [ · INCISO #numbering("a", ns.at(0))#if niv >= 2 and ns.len() >= 2 { numbering("i", ns.at(1)) }]
  }
  let tit = [#if _es-tp(c) [RESOLUCIÓN POSIBLE] else [SOLUCIÓN] · ACTIVIDAD #n#suf]
  let mostaza = c.resoluciones == "mostaza"
  block(breakable: true, fill: r.fondo, width: 100%, above: 10pt, below: if mostaza { 10pt } else { 12pt },
    stroke: if mostaza { 0.8pt + r.color.lighten(40%) } else { none },
    radius: 3pt, inset: (x: 12pt, y: 10pt))[
    #block(sticky: true, below: 6pt, text(fill: if mostaza { r.color.darken(10%) } else { oscuro }, weight: "bold", size: 8.5pt, tracking: 0.4pt, tit))
    #set text(size: if mostaza { 9.8pt } else { 9.6pt })
    #set enum(numbering: (..ns) => text(fill: oscuro, weight: "bold", numbering("a.", ns.pos().last())), body-indent: 0.5em)
    #cuerpo
  ]
}

// Aviso de que el documento incluye resoluciones (solo aparece con resolucion: true).
#let aviso-resoluciones() = context {
  let c = cfg.get()
  if not c.resolucion { return }
  let r = _res(c)
  if c.resoluciones == "mostaza" {
    block(width: 100%, above: 12pt, below: 6pt, breakable: false, fill: r.fondo, radius: 3pt, inset: (x: 12pt, y: 10pt))[
      #text(fill: r.color.darken(10%), weight: "bold", size: 8.5pt, tracking: 0.4pt)[RESOLUCIONES POSIBLES] \
      *Las resoluciones son orientativas.* Puede haber otras respuestas igualmente válidas, siempre que estén bien justificadas con los datos y con los conceptos de la unidad. Cada resolución aparece debajo de su actividad.]
  } else {
    block(fill: r.fondo, radius: 3pt, inset: (x: 12pt, y: 10pt), width: 100%, above: 10pt)[
      #text(fill: r.color.darken(20%), weight: "bold")[Resoluciones posibles.] Son orientativas: puede haber otras respuestas igualmente válidas, siempre que estén bien justificadas con los datos y con los conceptos de la unidad. Cada resolución aparece debajo de su actividad.]
  }
}

// Rótulo de inciso dentro de una resolución escrita en prosa: #inc[a] ...
//   Ancho fijo: lo que sigue (texto o una insignia vf) queda alineado sin importar la letra (i, m, w...).
#let inc(l) = context {
  let r = _res(cfg.get())
  box(width: 1.5em, text(fill: if cfg.get().resoluciones == "mostaza" { r.color } else { r.color.darken(20%) }, weight: "bold")[#l)])
}

// Comentario interno del equipo docente (solo con comentarios: true).
#let comentario(nombre, cuerpo) = context if cfg.get().comentarios {
  text(fill: tema().acento, weight: "bold")[\[De #nombre: #cuerpo\]]
}

// Rótulos de resolución.
#let conclusion(cuerpo) = block[#context text(fill: _res(cfg.get()).color.darken(20%), weight: "bold")[Conclusión:] #cuerpo]
#let evaluacion(cuerpo) = block[#context text(fill: _res(cfg.get()).color.darken(20%), weight: "bold")[Evaluación:] #cuerpo]
#let verdadero = context text(fill: _res(cfg.get()).color.darken(20%), weight: "bold")[El enunciado es verdadero.]
#let falso = context text(fill: tema().acento, weight: "bold")[El enunciado es falso.]

// Insignia V / F.
//   Ancho fijo: V y F ocupan lo mismo, así el texto que sigue queda alineado.
#let vf(x) = context box(fill: if x == "V" { tema().ok } else { tema().acento }, radius: 2pt, width: 1.15em, inset: (y: 1.5pt),
  align(center, text(fill: white, weight: "bold", size: 8.5pt, x)))

// Enunciado para decidir si es verdadero o falso: vof[...] (letra automática) o vof("c")[...]
#let _vof = counter("catedra-vof")
#let vof(..args) = context {
  let p = tema()
  let a = args.pos()
  let (l, cuerpo) = if a.len() == 2 { (a.at(0), a.at(1)) } else { (none, a.at(0)) }
  _vof.step()
  let letra = if l != none { l } else { context numbering("a", _vof.get().first()) }
  // Lista con filetes finos: letra en color, afirmación en cursiva y casillas V · F a la derecha para marcar.
  let casilla(t) = box(stroke: 0.7pt + p.secundario, radius: 2pt, width: 1.25em, height: 1.25em,
    align(center + horizon, text(size: 8pt, weight: "bold", fill: p.secundario, t)))
  block(breakable: false, stroke: (top: 0.5pt + p.linea), inset: (x: 3pt, y: 7pt), width: 100%, above: 0pt, below: 0pt,
    grid(columns: (0.95em, 1fr, auto), column-gutter: 8pt, align: (left + top, left + top, right + top),
      text(fill: p.acento, weight: "bold")[#letra)],
      text(style: "italic", cuerpo),
      [#casilla[V] #casilla[F]]))
}

// Situación o contexto de una actividad. `para`: "¿para qué?" de la actividad.
#let contexto(cuerpo, para: none) = context {
  let p = tema()
  block(fill: p.neutro-suave, radius: 3pt, inset: (x: 12pt, y: 10pt), width: 100%,
    above: if para != none { 6pt } else { 10pt }, below: if para != none { 8pt } else { 10pt }, breakable: true)[
    #if para != none {
      grid(columns: (auto, 1fr), column-gutter: 8pt,
        box(fill: p.primario, radius: 2pt, inset: (x: 5pt, y: 2.5pt), baseline: 30%, text(fill: white, weight: "bold", size: 7.5pt)[¿PARA QUÉ?]),
        text(fill: p.primario, weight: "bold", para))
      v(2pt)
    }
    #cuerpo
  ]
}

// Caso numerado dentro de un contexto: sit("i")[...]
#let sit(n, cuerpo) = context block(above: 4pt, below: 4pt,
  grid(columns: (0.7cm, 1fr), text(fill: tema().acento, weight: "bold")[#n)], cuerpo))

// Demostración en pasos con columna de justificación vacía para completar.
#let pasos(filas, titulo: [Demostración para justificar]) = context {
  let p = tema()
  let d(expr) = if type(expr) == content and expr.func() == math.equation { block(above: 2pt, below: 2pt, { set align(left); math.equation(block: true, expr.body) }) } else { expr }
  block(breakable: false, above: 8pt, below: 8pt, width: 100%)[
    #block(below: 5pt, text(fill: p.primario, weight: "bold", size: 8.5pt, tracking: 0.4pt, upper(titulo)))
    #table(columns: (1fr, 5.4cm), stroke: (x, y) => (bottom: 0.4pt + p.linea), inset: (x: 6pt, y: 5pt), align: left + horizon,
      fill: (_, y) => if y == 0 { p.primario-suave } else if calc.even(y) { p.neutro-suave } else { white },
      text(weight: "bold", size: 9pt, fill: p.primario)[Paso], text(weight: "bold", size: 9pt, fill: p.primario)[Justificación],
      ..filas.enumerate().map(((i, expr)) => (d(expr), text(fill: p.secundario, size: 9pt)[(#(i + 1)) ……………………………………])).flatten())
  ]
}

// Lista numerada (1), (2)... de justificaciones.
#let just(..js) = enum(numbering: "(1)", full: false, spacing: 4pt, body-indent: 0.5em, ..js.pos())

// Recuadro de consignas generales.
#let consignas(cuerpo, titulo: [CONSIGNAS GENERALES]) = context {
  let p = tema()
  block(fill: p.neutro-suave, radius: 3pt, inset: (x: 14pt, y: 12pt), width: 100%, above: 8pt, below: 10pt)[
    #block(below: 6pt, text(fill: p.secundario.darken(15%), weight: "bold", size: 8.5pt, tracking: 0.4pt, upper(titulo)))
    #set list(marker: text(fill: p.secundario)[•])
    #cuerpo
  ]
}
