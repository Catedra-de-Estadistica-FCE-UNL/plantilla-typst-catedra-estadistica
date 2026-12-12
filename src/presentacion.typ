// Presentaciones (diapositivas 16:9) y componentes para explicar pantallas.
//   #show: presentacion.with(titulo: [Uso elemental de Typst], subtitulo: [...])
//   = Sección            → diapositiva de sección (número grande y lista de sus diapositivas)
//   == Título            → diapositiva nueva
#import "config.typ": cfg, tema, texto-version
#import "asignaturas.typ": resolver-asignatura
#import "bloques.typ": rol, circulo, aviso-pendientes
#import "plantillas.typ": _base, titulo-texto

// La página es chica (16 × 9 cm) a propósito: así los componentes del paquete, pensados para
// texto de 10,5 pt, conservan su proporción. En pantalla completa se escala sola.
#let _ancho-diapo = 16cm
#let _alto-diapo = 9cm

#let _dos-cifras(n) = (if n < 10 { "0" } else { "" }) + str(n)

// Contador propio de secciones: los títulos sin numeración no avanzan counter(heading).
#let _secciones = counter("catedra-seccion")

// Sección vigente (último título de nivel 1 antes de este punto).
#let _seccion-actual() = {
  let hs = query(heading.where(level: 1).before(here()))
  if hs.len() > 0 { hs.last().body } else { none }
}

// Diapositivas de nivel 2 que pertenecen a la sección n.
#let _diapos-de(n) = query(heading.where(level: 2)).filter(diapo => _secciones.at(diapo.location()).first() == n)

// Portada: fondo primario, banda oscura a la derecha con un recuadro de acento.
#let _portada-presentacion(p, sup, titulo, subtitulo, autor, version) = page(
  fill: p.primario, header: none, footer: none,
  margin: (left: 1.4cm, right: 5.2cm, y: 1.1cm),
  background: {
    place(top + right, rect(width: 3.8cm, height: 100%, fill: p.primario-oscuro))
    place(top + right, dx: -3.8cm + 0.6cm, dy: 1.1cm, rect(width: 1.2cm, height: 1.2cm, fill: p.acento))
    place(bottom + right, dx: -0.6cm, dy: -1.1cm, block(width: 2.6cm, {
      set par(justify: false, leading: 0.45em)
      set text(size: 7pt, fill: p.primario-claro)
      align(right)[Cátedra de Estadística \ FCE-UNL]
    }))
  },
)[
  #set par(justify: false, leading: 0.5em)
  #align(horizon)[
    #text(size: 7.5pt, weight: "bold", fill: p.primario-claro, tracking: 0.6pt, upper(sup))
    #v(6pt)
    #text(size: 27pt, weight: "bold", fill: white, titulo)
    #if subtitulo != none { v(6pt); text(size: 12pt, fill: p.primario-claro, subtitulo) }
  ]
  #place(bottom + left, text(size: 7.5pt, fill: p.primario-claro)[
    #if autor != none [#autor#if version != none [ · ]]#texto-version(version)])
]

// Diapositiva de sección: número grande, título y lista de sus diapositivas.
#let _diapo-seccion(p, it) = page(fill: p.primario, header: none, footer: none, background: none,
  margin: (x: 1.4cm, y: 1.1cm))[
  #set par(justify: false, leading: 0.5em)
  #_secciones.step()
  #context {
    let n = _secciones.get().first()
    let subs = _diapos-de(n)
    align(horizon, grid(columns: (auto, 1fr), column-gutter: 0.9cm, align: horizon,
      text(size: 64pt, weight: "bold", fill: p.acento, _dos-cifras(n)),
      {
        text(size: 22pt, weight: "bold", fill: white, it.body)
        if subs.len() > 0 {
          v(8pt)
          set text(size: 9.5pt, fill: p.primario-claro)
          for diapo in subs { block(above: 4pt, below: 0pt, diapo.body) }
        }
      }))
  }
]

// Título de una diapositiva (nivel 2): rótulo de la sección, título y filete de acento.
#let _titulo-diapo(p, it) = {
  pagebreak(weak: true)
  block(width: 100%, above: 0pt, below: 0.4cm, sticky: true, breakable: false)[
    #set par(justify: false, leading: 0.4em)
    #context {
      let s = _seccion-actual()
      if s != none { block(below: 4pt, text(size: 6.5pt, weight: "bold", fill: p.acento, tracking: 0.4pt, upper(s))) }
    }
    #text(size: 16pt, weight: "bold", fill: p.primario, it.body)
  ]
}

// ---------------------------------------------------------------------------
// presentacion: diapositivas 16:9
// ---------------------------------------------------------------------------
#let presentacion(
  asignatura: "catedra",
  titulo: [],
  subtitulo: none,
  sup: auto,          // rótulo superior de la portada (por defecto, la asignatura)
  autor: none,        // texto al pie de la portada
  detalle: auto,      // texto del pie de las diapositivas (por defecto, el título)
  version: auto,
  doc,
) = {
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let sup = if sup == auto { a.nombre } else { sup }
  let detalle-pagina = if detalle == auto { titulo } else { detalle }
  set document(title: titulo-texto(titulo), author: "Cátedra de Estadística · FCE-UNL")
  show: _base.with(p, tam: 10.5pt, interlineado: 0.55em, parrafos: 0.75em)
  set par(justify: false)
  set text(hyphenate: false)
  set page(width: _ancho-diapo, height: _alto-diapo,
    margin: (left: 1cm, right: 0.9cm, top: 0.55cm, bottom: 0.85cm),
    background: place(top + left, rect(width: 0.2cm, height: 100%, fill: p.primario)),
    footer-descent: 35%,
    footer: context {
      set text(size: 6.5pt, fill: p.secundario)
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        [#a.nombre · FCE-UNL#if detalle-pagina != none [ · #detalle-pagina]],
        box(fill: p.primario, inset: (x: 5pt, y: 2.5pt), text(fill: white, weight: "bold", counter(page).display())))
    })
  set list(spacing: 0.65em, marker: (text(fill: p.acento)[•], text(fill: p.acento)[–]))
  set enum(spacing: 0.65em, numbering: n => text(fill: p.acento, weight: "bold")[#n.])
  show raw.where(block: true): it => block(fill: p.neutro-suave, radius: 3pt, inset: (x: 9pt, y: 7pt), width: 100%,
    text(size: 0.85em, it))
  show raw.where(block: false): it => box(fill: p.neutro-suave, inset: (x: 2.5pt), outset: (y: 2pt), radius: 2pt, it)
  show heading.where(level: 1): it => _diapo-seccion(p, it)
  show heading.where(level: 2): it => _titulo-diapo(p, it)
  show heading.where(level: 3): it => block(above: 8pt, below: 5pt, sticky: true, text(fill: p.primario, weight: "bold", it.body))
  cfg.update((asignatura: a, tipo: "presentacion", estilo: "banda", resolucion: false, resoluciones: "verde", comentarios: false))
  _portada-presentacion(p, sup, titulo, subtitulo, autor, version)
  aviso-pendientes()
  doc
}

// Índice de secciones (con enlaces): == Contenido  #indice()
#let indice() = context {
  let p = tema()
  let hs = query(heading.where(level: 1))
  grid(columns: (auto, 1fr), column-gutter: 10pt, row-gutter: 10pt, align: horizon,
    ..hs.enumerate().map(((i, seccion)) => (
      text(size: 19pt, weight: "bold", fill: p.acento, _dos-cifras(i + 1)),
      link(seccion.location(), text(size: 13pt, weight: "bold", fill: p.primario, seccion.body)),
    )).flatten())
}

// ---------------------------------------------------------------------------
// Componentes para explicar pantallas (sirven también fuera de las presentaciones)
// ---------------------------------------------------------------------------

// Número en círculo con borde blanco, para marcar zonas sobre una captura.
#let _insignia(n, c) = circle(radius: 7pt, fill: c, stroke: 1pt + white,
  align(center + horizon, text(fill: white, weight: "bold", size: 8.5pt)[#n]))

// Captura de pantalla con zonas resaltadas y numeradas.
//   captura(image("src/pantalla.png"), alto: 5cm,
//     recorte: (0%, 0%, 40%, 60%),                  // (x0, y0, x1, y1) de la imagen completa
//     marcas: ((5%, 23%, 52%, 31%),                 // (x, y, ancho, alto) en proporción de la imagen completa
//              (5%, 58%, 21%, 21%, 3),              // quinto elemento: número propio (none = sin número)
//              (x: 15%, y: 9%, ancho: 41%, alto: 90%, insignia: center + horizon)))  // dónde va el número
//   La imagen se pasa con image(...) desde el documento (la ruta es relativa al documento).
//   Se indica ancho o alto (no los dos); sin ninguno ocupa el ancho disponible.
#let captura(img, marcas: (), recorte: none, ancho: auto, alto: auto, color: "acento") = context {
  let (c, _) = rol(tema(), color)
  let (x0, y0, x1, y1) = if recorte == none { (0%, 0%, 100%, 100%) } else { recorte }
  let fx = (x1 - x0) / 100%
  let fy = (y1 - y0) / 100%
  layout(disp => {
    // proporción de la imagen (tamaño natural)
    let nat = measure({ set image(width: auto, height: auto); img })
    let asp = nat.width / nat.height
    // tamaño de la parte visible: el pedido o, sin indicación, el ancho disponible sin pasarse del alto disponible
    let asp-vis = asp * fx / fy
    let (wv, hv) = if alto != auto and ancho == auto { (alto * asp-vis, alto) } else {
      let w = if ancho == auto { disp.width }
        else if type(ancho) == ratio { ancho * disp.width }
        else if type(ancho) == relative { ancho.ratio * disp.width + ancho.length } else { ancho }
      if ancho == auto and w / asp-vis > disp.height and disp.height != float.inf * 1pt { (disp.height * asp-vis, disp.height) }
      else { (w, w / asp-vis) }
    }
    // imagen completa con los dos lados fijos (con un solo lado, typst la recorta al ancho del contenedor)
    let (W, H) = (wv / fx, hv / fy)
    let completa = { set image(width: W, height: H, fit: "stretch"); img }
    box(width: W * fx, height: H * fy, {
      box(width: W * fx, height: H * fy, clip: true, radius: 3pt, stroke: 0.6pt + tema().linea,
        place(top + left, dx: -x0 * W, dy: -y0 * H, completa))
      for (i, r) in marcas.enumerate() {
        let d = if type(r) == dictionary { r } else {
          (x: r.at(0), y: r.at(1), ancho: r.at(2), alto: r.at(3), n: r.at(4, default: auto))
        }
        let n = d.at("n", default: auto)
        let n = if n == auto { i + 1 } else { n }
        let ins = d.at("insignia", default: top + left)
        let (x, y) = ((d.x - x0) * W, (d.y - y0) * H)
        let (w, alto-marca) = (d.ancho * W, d.alto * H)
        place(top + left, dx: x, dy: y, rect(width: w, height: alto-marca, radius: 2pt, stroke: 1.6pt + c, fill: c.transparentize(88%)))
        if n != none {
          let cx = x + if ins.x == center { w / 2 } else if ins.x == right { w } else { 0pt }
          let cy = y + if ins.y == horizon { alto-marca / 2 } else if ins.y == bottom { alto-marca } else { 0pt }
          place(top + left, dx: cx - 7pt, dy: cy - 7pt, _insignia(n, c))
        }
      }
    })
  })
}

// Lista numerada con los mismos círculos que las marcas de una captura.
//   leyenda([Proyectos], [Paquete])            → ① Proyectos ② Paquete
//   desde: 3 empieza en ③ (si la captura anterior ya usó 1 y 2)
#let leyenda(..items, desde: 1, color: "acento", espacio: 0.6em) = context {
  let (c, _) = rol(tema(), color)
  grid(columns: (auto, 1fr), column-gutter: 6pt, row-gutter: espacio, align: left + top,
    ..items.pos().enumerate().map(((i, t)) => (_insignia(desde + i, c), pad(top: 1.5pt, t))).flatten())
}

// Ventana de navegador mínima alrededor de una captura o de una réplica de pantalla:
//   ventana(url: "servicios.unl.edu.ar/aulavirtual/fce")[#captura(...)]
//   url: none deja solo los tres puntos. El contenido ocupa la ventana sin márgenes.
#let ventana(cuerpo, url: none, ancho: 100%) = context {
  let p = tema()
  let borde = p.secundario.lighten(65%)
  block(breakable: false, width: ancho, radius: 6pt, clip: true, stroke: 0.6pt + borde, above: 10pt, below: 6pt)[
    #block(width: 100%, fill: p.neutro-suave, inset: (x: 10pt, y: 6pt), below: 0pt,
      grid(columns: (auto, 1fr), column-gutter: 12pt, align: horizon,
        stack(dir: ltr, spacing: 4pt, ..range(3).map(_ => circle(radius: 3pt, fill: p.secundario.lighten(55%)))),
        if url != none { box(width: 100%, fill: white, radius: 4pt, inset: (x: 8pt, y: 3pt),
          text(size: 7.5pt, fill: p.secundario, url)) } else { box(height: 7.5pt + 6pt) }))
    #block(width: 100%, above: 0pt, below: 0pt, cuerpo)
  ]
}

// Columnas lado a lado: columnas([...], [...], anchos: (3fr, 2fr))
#let columnas(..cols, anchos: auto, espacio: 0.6cm, alinear: horizon) = {
  let cs = cols.pos()
  grid(columns: if anchos == auto { (1fr,) * cs.len() } else { anchos }, column-gutter: espacio, align: alinear, ..cs)
}

// Botón de la interfaz dentro del texto: «apretar #boton[↓]»
#let boton(t) = context {
  let p = tema()
  box(fill: white, stroke: 0.6pt + p.secundario, radius: 3pt, inset: (x: 4pt), outset: (y: 2.5pt),
    text(size: 0.9em, weight: "bold", fill: p.tinta, t))
}

// Pasos con flechas: flujo([Pull], ([Editar], [el main.typ]), [Push])
//   cada paso es contenido o (título, detalle)
#let flujo(..pasos, color: "primario") = context {
  let p = tema()
  let (c, s) = rol(p, color)
  let ps = pasos.pos()
  let celdas = ()
  for (i, x) in ps.enumerate() {
    if i > 0 { celdas.push(grid.cell(inset: (x: 2pt), text(size: 13pt, weight: "bold", fill: p.acento)[→])) }
    let (t, d) = if type(x) == array { (x.at(0), x.at(1, default: none)) } else { (x, none) }
    celdas.push(grid.cell(fill: s, stroke: (top: 2.5pt + c), inset: (x: 5pt, y: 7pt), align: left + top, {
      set par(justify: false, leading: 0.45em)
      [#circulo(i + 1) #text(weight: "bold", fill: c, t)]
      if d != none { block(above: 6pt, text(size: 0.88em, d)) }
    }))
  }
  grid(columns: range(ps.len()).map(i => if i == 0 { (1fr,) } else { (auto, 1fr) }).flatten(), align: horizon, ..celdas)
}

// Réplica de la portada de una unidad en el aula virtual (banner HTML del aula), dentro de una ventana.
//   portada-aula(unidad: [Unidad I], titulo: [Estadística descriptiva],
//     recursos: ([Actividad Introductoria], [Cuaderno Interactivo de Estudio], [Guion de clase],
//                [Trabajo Práctico], [Resoluciones TP], [Autoevaluación]))
//   Los recursos se numeran en orden y se reparten en dos columnas (1-3 a la izquierda, 4-6 a la derecha).
#let portada-aula(unidad: [Unidad I], titulo: [], recursos: (), url: "servicios.unl.edu.ar/aulavirtual/fce") = context {
  let p = tema()
  let boton-aula(n, t) = box(width: 100%, height: 1.45cm, fill: white.transparentize(92%), stroke: 0.6pt + white.transparentize(72%), radius: 5pt, inset: (x: 10pt),
    align(horizon, grid(columns: (1cm, 1fr, 0.6cm), align: (left + horizon, left + horizon, right + horizon),
      circle(radius: 0.4cm, fill: p.acento, align(center + horizon, text(fill: white, weight: "bold", size: 11pt)[#n])),
      text(fill: white, weight: "bold", size: 10pt, t),
      text(fill: p.acento.lighten(40%), weight: "bold", size: 12pt)[↗])))
  let filas = calc.ceil(recursos.len() / 2)
  let celdas = range(filas).map(r => (r, r + filas)).flatten().map(i => if i < recursos.len() { boton-aula(i + 1, recursos.at(i)) } else { [] })
  ventana(url: url, block(breakable: false, width: 100%, inset: 16pt, above: 0pt,
    fill: gradient.linear(p.primario.lighten(4%), p.primario, p.primario.darken(22%), angle: 25deg))[
    #set par(justify: false)
    #text(fill: p.primario-claro, size: 8pt, tracking: 0.3em, upper(unidad))
    #v(-4pt)
    #text(fill: white, weight: "bold", size: 24pt, titulo)
    #v(-6pt)
    #line(length: 1.5cm, stroke: 2.5pt + p.acento)
    #v(8pt)
    #grid(columns: (1fr, 1fr), row-gutter: 8pt, column-gutter: 12pt, ..celdas)
  ])
}
