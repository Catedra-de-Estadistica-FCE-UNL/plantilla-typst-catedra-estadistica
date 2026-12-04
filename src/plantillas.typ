// Plantillas de documento. Cada una se usa como regla show:
//   #show: cuaderno.with(asignatura: "ea", unidad: 1, titulo: [...])
#import "config.typ": cfg, tema, fuentes, texto-version, ordinales
#import "asignaturas.typ": resolver-asignatura
#import "actividad.typ": reglas-incisos
#import "bloques.typ": ficha as _ficha, destacar, aviso-pendientes

// ---------------------------------------------------------------------------
// Estilo base (texto, párrafos, matemática). Listas y enumeraciones por defecto.
// ---------------------------------------------------------------------------
#let _base(p, doc, tam: 10.5pt, interlineado: 0.62em, parrafos: 0.9em) = {
  set text(font: fuentes, size: tam, lang: "es", region: "ar", fill: p.tinta)
  set par(justify: true, leading: interlineado, spacing: parrafos)
  show math.equation: it => { show ",": math.class("normal", ","); it }
  show link: set text(fill: p.primario)
  show table.cell: set par(justify: false)
  doc
}

// Numeración de títulos: "1." en nivel 1, "1.1" en los siguientes.
#let _num-titulo(..n) = { let n = n.pos(); if n.len() == 1 [#n.first().] else { n.map(str).join(".") } }

// Títulos en barra de color (familia cuaderno / TP / modalidad / consigna).
#let _titulos-banda(p, doc) = {
  show heading.where(level: 1): it => {
    let num = it.numbering != none
    block(above: 16pt, below: 8pt, sticky: true, breakable: false,
      grid(columns: if num { (1.35cm, 1fr) } else { (1fr,) }, fill: if num { (p.acento, p.primario) } else { p.primario },
        inset: (x: 10pt, y: 7.5pt), align: horizon,
        ..if num { (align(center, text(fill: white, weight: "bold", size: 12pt, counter(heading).display("1"))),) },
        text(fill: white, weight: "bold", size: 12.5pt, it.body)))
  }
  show heading.where(level: 2): it => block(above: 12pt, below: 6pt, sticky: true)[
    #box(width: 7pt, height: 7pt, fill: p.acento) #h(3pt)
    #text(fill: p.primario, weight: "bold", size: 11.5pt)[#if it.numbering != none [#counter(heading).display() ]#it.body]]
  show heading.where(level: 3): it => block(above: 10pt, below: 5pt, sticky: true, text(fill: p.primario, weight: "bold", size: 10.5pt, it.body))
  doc
}

// Títulos sobrios con filete (protocolos, acuerdos).
#let _titulos-sobrios(p, doc) = {
  show heading.where(level: 1): it => block(above: 18pt, below: 9pt, sticky: true, stack(dir: ttb, spacing: 4pt,
    text(size: 13pt, weight: "bold", fill: p.primario)[#if it.numbering != none [#counter(heading).display(it.numbering) ]#it.body],
    line(length: 100%, stroke: 0.8pt + p.primario)))
  show heading.where(level: 2): it => block(above: 12pt, below: 6pt, sticky: true,
    text(size: 11pt, weight: "bold", fill: p.primario)[#if it.numbering != none [#counter(heading).display(it.numbering) ]#it.body])
  show heading.where(level: 3): it => block(above: 10pt, below: 5pt, sticky: true, text(weight: "bold", fill: p.primario, it.body))
  set text(hyphenate: false)
  set list(spacing: 6pt, marker: (text(fill: p.acento)[■], text(fill: p.acento)[–]))
  set enum(spacing: 6pt, numbering: n => text(fill: p.primario, weight: "bold")[#n.])
  doc
}

// Títulos de color sin filete (programas).
#let _titulos-institucionales(p, doc) = {
  show heading.where(level: 1): it => { v(0.8em); text(12.5pt, fill: p.primario, weight: "bold", it); v(0.3em) }
  set text(hyphenate: auto)
  show table.cell.where(x: 1): set par(justify: true)
  doc
}

// ---------------------------------------------------------------------------
// Encabezados y pies
// ---------------------------------------------------------------------------
#let _pie-texto(a) = [Cátedra de Estadística · #if a.carrera != none [#a.carrera · ]FCE-UNL]

#let _pagina-banda(a, detalle, version) = {
  let p = a.paleta
  (
    margin: (top: 2.1cm, bottom: 2cm, x: 2cm),
    header: context if counter(page).get().first() > 1 {
      set text(size: 8.5pt, fill: p.secundario)
      grid(columns: (1fr, auto), align: (left + horizon, right + horizon),
        [#text(fill: p.primario, weight: "bold", a.nombre)#if detalle != none [ · #detalle]],
        box(fill: p.acento, inset: (x: 7pt, y: 3pt), text(fill: white, weight: "bold", counter(page).display())))
    },
    footer: {
      set text(size: 8pt, fill: p.secundario)
      grid(columns: (1fr, auto), _pie-texto(a), texto-version(version))
    },
  )
}

#let _pagina-sobria(a, detalle, version) = {
  let p = a.paleta
  (
    margin: (top: 2.4cm, bottom: 2.2cm, x: 2.4cm),
    header: context if counter(page).get().first() > 1 {
      set text(size: 8.5pt, fill: p.secundario)
      [#a.nombre#if detalle != none [ · #detalle]]
    },
    footer: context {
      set text(size: 8.5pt, fill: p.secundario)
      line(length: 100%, stroke: 0.4pt + p.secundario)
      v(-4pt)
      grid(columns: (1fr, auto), [Cátedra de Estadística · Facultad de Ciencias Económicas · UNL],
        [#texto-version(version)#if counter(page).final().first() > 1 [ · Pág. #counter(page).display()]])
    },
  )
}

#let _pagina-institucional(a, detalle, version) = (
  margin: (x: 2.5cm, top: 2.8cm, bottom: 2.5cm),
  header: context if counter(page).get().first() > 1 {
    set text(8pt, fill: gray)
    [#detalle #h(1fr) FCE – UNL]
  },
  numbering: "1",
)

// ---------------------------------------------------------------------------
// Portadas. Las de banda se dibujan en el fondo de la página 1 y devuelven
// el espacio que ocupa la banda dentro del área de texto.
// ---------------------------------------------------------------------------

// Banda con recuadro de acento a la izquierda (cuaderno, modalidad).
#let _portada-banda(p, rotulo, sup, titulo) = (
  fondo: {
    place(top + left, rect(width: 100%, height: 5.2cm, fill: p.primario))
    place(top + left, dx: 1.5cm, dy: 1cm, box(fill: p.acento, width: 2.4cm, height: 3cm,
      align(center + horizon, text(fill: white, weight: "bold", hyphenate: false, rotulo))))
    place(top + left, dx: 4.6cm, dy: 0.95cm, block(width: 13.5cm)[
      #set par(justify: false)
      #text(fill: p.primario-claro, size: 9pt, sup) \
      #v(4pt)
      #text(fill: white, weight: "bold", size: 21pt, hyphenate: false, titulo)])
  },
  espacio: 3.3cm + 0.75em,
)

// Banda con número gigante (trabajo práctico, consigna).
#let _portada-numero(p, numero, sup, titulo, sub, tam: 25pt) = (
  fondo: {
    place(top + left, rect(width: 100%, height: 4.9cm, fill: p.primario))
    place(top + left, dy: 4.9cm, rect(width: 100%, height: 2pt, fill: p.acento))
    place(top + left, dx: 14.8cm, dy: 0.1cm, text(fill: p.primario.lighten(16%), weight: "bold", size: 96pt, str(numero)))
    place(top + left, dx: 2cm, dy: 0.75cm, block(width: 14cm)[
      #set par(leading: 0.5em, justify: false)
      #text(fill: p.primario-claro, weight: "bold", size: 8.5pt, tracking: 2.5pt, upper(sup))
      #v(2pt)
      #text(fill: white, weight: "bold", size: tam, hyphenate: false, titulo)
      #v(-2pt)
      #box(fill: p.acento, width: 1.4cm, height: 2.5pt)
      #if sub != none { v(1pt); text(fill: p.primario-claro.lighten(40%), size: 10.5pt, sub) }])
  },
  espacio: 3.4cm,
)

// Encabezado sobrio en el flujo (protocolos, acuerdos).
#let _portada-sobria(p, sup, titulo, sub) = {
  block(width: 100%, inset: (bottom: 10pt), stroke: (bottom: 2pt + p.primario))[
    #text(size: 9pt, weight: "bold", fill: p.secundario, tracking: 2pt, upper(sup)) \
    #v(1pt)
    #text(size: 20pt, weight: "bold", fill: p.primario, titulo)
    #if sub != none [\ #text(size: 10pt, fill: p.secundario, sub)]
  ]
  v(4pt)
}

// Encabezado institucional centrado (programas).
#let _portada-institucional(p, titulo, sub) = {
  align(center)[
    #text(10pt, weight: "bold")[UNIVERSIDAD NACIONAL DEL LITORAL] \
    #text(10pt, weight: "bold")[FACULTAD DE CIENCIAS ECONÓMICAS] \
    #text(10pt)[Departamento de Matemática – Cátedra de Estadística]
    #v(1em)
    #text(15pt, weight: "bold", fill: p.primario, titulo)
    #if sub != none { [ \ ]; v(0.2em); text(11pt, sub) }
  ]
  v(1em)
}

// Convierte contenido simple en texto plano para los metadatos del PDF.
#let titulo-texto(t) = {
  if t == none { return none }
  if type(t) == str { return t }
  if t.has("text") { return t.text }
  if t.has("children") { return t.children.map(titulo-texto).filter(x => x != none).join("") }
  if t.has("body") { return titulo-texto(t.body) }
  if t.func() == [ ].func() { return " " }
  none
}

// Permite elegir la versión al compilar sin tocar el documento:
//   typst compile --input resolucion=true main.typ   (o false)
#let _resolucion(valor) = {
  let r = sys.inputs.at("resolucion", default: none)
  if r == none { valor } else { r in ("true", "si", "sí", "1") }
}

// ---------------------------------------------------------------------------
// Núcleo común
// ---------------------------------------------------------------------------
#let _documento(a, tipo, titulo-doc, pagina, fondo, titulos, inicio, numerar,
  estilo: "banda", resolucion: false, resoluciones: "verde", comentarios: false, incisos: none, guiones: true, hoja: "a4", extra: (:), doc) = {
  let p = a.paleta
  set document(title: titulo-doc, author: "Cátedra de Estadística · FCE-UNL")
  show: if estilo == "banda" { _base.with(p) } else { _base.with(p, tam: 11pt, interlineado: 0.65em, parrafos: if estilo == "sobria" { 0.9em } else { 1em }) }
  assert(hoja in ("a4", "ajustada"), message: "hoja: \"a4\" o \"ajustada\"")
  // "ajustada": ancho A4 y alto según el contenido (documentos de una sola hoja, como los cronogramas)
  set page(paper: "a4", ..pagina, background: if fondo != none { context if here().page() == 1 { fondo } })
  set page(height: auto) if hoja == "ajustada"
  set text(hyphenate: if guiones { auto } else { false })
  show: titulos.with(p)
  show: d => if incisos != none { reglas-incisos(incisos, p, d) } else { d }
  set heading(numbering: numerar)
  // secciones y fórmulas son figuras (para poder citarlas), pero se muestran tal cual, sin centrar
  show figure.where(kind: "catedra-sec"): it => align(start, it.body)
  show figure.where(kind: "catedra-formula"): it => align(start, it.body)
  cfg.update((asignatura: a, tipo: tipo, estilo: estilo, resolucion: resolucion, resoluciones: resoluciones, comentarios: comentarios) + extra)
  inicio
  aviso-pendientes()
  doc
}

// ---------------------------------------------------------------------------
// documento: genérico (modalidad, programa, protocolo, acuerdos, guías...)
//   portada: "sobria" | "institucional" | "banda" | "numero" | none
// ---------------------------------------------------------------------------
#let documento(
  asignatura: "catedra",
  titulo: [],
  subtitulo: none,
  sup: auto,          // rótulo superior de la portada (por defecto, la asignatura)
  rotulo: none,       // texto del recuadro de acento (portada "banda") o número (portada "numero")
  detalle: auto,      // texto del encabezado de página (por defecto, el título)
  portada: "sobria",
  numerar: auto,      // numeración de títulos: auto = "1." / "1.1"; none = sin números
  version: auto,
  guiones: true,      // separación en sílabas al justificar
  hoja: "a4",         // "ajustada": el alto de la hoja sigue al contenido (documentos de una sola hoja)
  doc,
) = {
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let sup = if sup == auto { a.nombre } else { sup }
  let det = if detalle == auto { titulo } else { detalle }
  let estilo = if portada in ("banda", "numero", none) { "banda" } else { portada }
  let pagina = if estilo == "banda" { _pagina-banda(a, det, version) }
    else if estilo == "sobria" { _pagina-sobria(a, det, version) } else { _pagina-institucional(a, det, version) }
  let (fondo, inicio) = if portada == "banda" {
    let r = _portada-banda(p, if rotulo == none { [] } else { text(size: 13pt, rotulo) }, sup, titulo)
    (r.fondo, v(r.espacio) + if subtitulo != none { text(size: 11pt, fill: p.secundario, subtitulo) })
  } else if portada == "numero" {
    let r = _portada-numero(p, if rotulo == none { "" } else { rotulo }, sup, titulo, subtitulo)
    (r.fondo, v(r.espacio))
  } else if portada == "sobria" {
    (none, _portada-sobria(p, sup, titulo, subtitulo))
  } else if portada == "institucional" {
    (none, _portada-institucional(p, titulo, subtitulo))
  } else { (none, none) }
  let titulos = if estilo == "banda" { _titulos-banda } else if estilo == "sobria" { _titulos-sobrios } else { _titulos-institucionales }
  _documento(a, "documento", titulo-texto(titulo), pagina, fondo, titulos,
    inicio, if numerar == auto { if estilo == "institucional" { "1." } else { _num-titulo } } else { numerar },
    estilo: estilo, guiones: guiones, hoja: hoja, doc)
}

// ---------------------------------------------------------------------------
// cuaderno: Cuaderno Interactivo de Estudio
// ---------------------------------------------------------------------------
//   formulas-con-unidad: true numera las fórmulas "2-1", "2-2"...
#let cuaderno(asignatura: "ea", unidad: 1, titulo: [], version: auto, guiones: true, formulas-con-unidad: false, doc) = {
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let r = _portada-banda(p, [#text(size: 8pt)[UNIDAD] \ #text(size: 40pt)[#unidad]],
    [#a.banner · Cuaderno Interactivo de Estudio], titulo)
  _documento(a, "cuaderno", "Cuaderno Interactivo de Estudio · Unidad " + str(unidad),
    _pagina-banda(a, [Unidad #unidad: #titulo], version), r.fondo, _titulos-banda, v(r.espacio), none, guiones: guiones,
    extra: (unidad: unidad, prefijo-formulas: if formulas-con-unidad { str(unidad) + "-" } else { "" }), doc)
}

// Sección de cuaderno con tiempo estimado. Alimenta la hoja de ruta.
//   sec([¿Qué es la estadística?], min: 5)                  se numera sola: 1.1, 1.2... (unidad.n)
//   sec([Medidas de posición], min: 10)<s-posicion>         etiqueta para citarla: «@s-posicion» → «sección 1.9»
//   sec(none, [Video introductorio], min: 10, video: 5, oculta: true)  sin número (solo registra y muestra el tiempo)
//   sec("1.1", [...])                                        número explícito (forma anterior)
//   video: minutos de video incluidos · ruta: título distinto para la hoja de ruta
#let _texto-sec(n) = context {
  let u = cfg.get().at("unidad", default: none)
  if u != none [#u.#n] else [#n]
}
#let _cuerpo-sec(numero, titulo, min, video, oculta, ruta) = context {
  let p = tema()
  [#metadata((num: numero, titulo: if ruta == auto { titulo } else { ruta }, min: min, video: video))<catedra-sec>]
  let tiempo = if min > 0 {
    align(right, text(size: 8.8pt, fill: p.secundario)[⏱ Tiempo estimado de lectura y comprensión: *#min min*#if video > 0 [ (incluye #video min de video)]])
  }
  if not oculta {
    v(10pt)
    // el tiempo va pegado a la barra (es de la sección) y separado de lo que sigue
    block(sticky: true, breakable: false, below: 16pt)[
      #block(below: 3pt, grid(columns: if numero != none { (1.35cm, 1fr) } else { (1fr,) }, rows: 0.95cm,
        fill: if numero != none { (p.acento, p.primario) } else { p.primario }, align: horizon,
        ..if numero != none { (align(center, text(fill: white, weight: "bold", size: 12pt, numero)),) },
        pad(left: 10pt, text(fill: white, weight: "bold", size: 12.5pt, titulo))))
      #tiempo]
  } else { tiempo }
}
#let sec(..args, min: 0, video: 0, oculta: false, ruta: auto) = {
  let pos = args.pos()
  let (numero, titulo) = if pos.len() == 1 { (auto, pos.at(0)) } else { (pos.at(0), pos.at(1)) }
  if numero == none { return _cuerpo-sec(none, titulo, min, video, oculta, ruta) }
  let numerar = if numero == auto { _texto-sec } else { _ => numero }
  figure(kind: "catedra-sec", supplement: [sección], outlined: false, numbering: numerar,
    context _cuerpo-sec(numerar(counter(figure.where(kind: "catedra-sec")).get().first()), titulo, min, video, oculta, ruta))
}

// Hoja de ruta generada a partir de las secciones (con enlaces a cada una).
//   salto: el contenido de la unidad empieza en página nueva
#let hoja-de-ruta(titulo: [Hoja de ruta de la unidad], salto: true) = context {
  let p = tema()
  let ss = query(<catedra-sec>)
  let tot = ss.map(m => m.value.min).sum(default: 0)
  let vid = ss.map(m => m.value.video).sum(default: 0)
  // above cuenta desde el recuadro: suma la altura de la pestaña que sobresale (17pt)
  block(stroke: 0.8pt + p.primario, radius: 3pt, inset: 10pt, width: 100%, above: 17pt + 6pt)[
    #place(top + left, dx: -2pt, dy: -17pt, box(fill: p.primario, inset: (x: 6pt, y: 3pt), text(fill: white, weight: "bold", size: 9pt, titulo)))
    #set text(size: 9.3pt)
    #table(columns: (1cm, 1fr, 1.6cm, 1.2cm), stroke: none, inset: (x: 3pt, y: 2.6pt), align: (left, left, right, right),
      text(size: 8pt, fill: p.secundario)[], text(size: 8pt, fill: p.secundario)[],
      text(size: 8pt, fill: p.secundario, weight: "bold")[Tiempo], text(size: 8pt, fill: p.secundario, weight: "bold")[Página],
      ..ss.map(m => {
        let v = m.value
        let l = m.location()
        (text(fill: p.acento, weight: "bold", if v.num == none [] else { v.num }),
          link(l)[#text(fill: p.tinta, v.titulo) #box(width: 1fr, repeat[. ])],
          [#v.min min],
          link(l, text(fill: p.secundario)[pág. #counter(page).at(l).first()]))
      }).flatten(),
      table.cell(colspan: 4, inset: 0pt, v(4pt)),
      table.hline(stroke: 0.6pt + p.secundario),
      ..([], text(weight: "bold")[Tiempo total estimado#if vid > 0 [ (incluye #vid min de video)]], text(weight: "bold")[#tot min], [])
        .map(c => table.cell(inset: (x: 3pt, top: 7pt, bottom: 3pt), c)))
  ]
  if salto { pagebreak(weak: true) }
}

// ---------------------------------------------------------------------------
// tp: Trabajo Práctico
//   resoluciones: "verde" | "mostaza" (estilo de las cajas de resolución)
// ---------------------------------------------------------------------------
#let tp(asignatura: "ea", numero: 1, unidad: none, titulo: none, resolucion: false, resoluciones: "verde", version: auto, guiones: true, doc) = {
  let resolucion = _resolucion(resolucion)
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let sub = if unidad != none or titulo != none [#if unidad != none [Unidad #unidad]#if unidad != none and titulo != none [ · ]#titulo]
  let r = _portada-numero(p, numero, a.nombre, [Trabajo Práctico Nº #numero], sub)
  _documento(a, "tp", "Trabajo Práctico Nº " + str(numero) + if unidad != none { " · Unidad " + str(unidad) } else { "" },
    _pagina-banda(a, [Trabajo Práctico Nº #numero#if unidad != none [ · Unidad #unidad]], version),
    r.fondo, _titulos-banda, v(r.espacio), none,
    resolucion: resolucion, resoluciones: resoluciones, incisos: "caja", guiones: guiones, doc)
}

// ---------------------------------------------------------------------------
// consigna: actividades evaluativas (AATD u otras)
// ---------------------------------------------------------------------------
#let consigna(
  asignatura: "ea",
  sigla: "AATD",
  numero: 1,
  nombre: [Actividad Aplicada para la Toma de Decisiones],
  titulo: none,
  ficha: none,        // ((rótulo, valor), ...) en tarjetas debajo de la portada
  resolucion: false,
  version: auto,
  doc,
) = {
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let r = _portada-numero(p, numero, a.nombre, [#nombre #numero], titulo, tam: 20pt)
  _documento(a, "consigna", sigla + " " + str(numero),
    _pagina-banda(a, [#sigla #numero], version), r.fondo, _titulos-banda,
    v(r.espacio) + if ficha != none { _ficha(..ficha) }, none, resolucion: resolucion, doc)
}

// ---------------------------------------------------------------------------
// examen: parciales y finales (semántica del paquete de parciales)
// ---------------------------------------------------------------------------
#let _fnum(s) = {
  let partes = s.split(".")
  let e = partes.at(0)
  if e.len() > 4 {
    let g = ()
    while e.len() > 3 { g.insert(0, e.slice(-3)); e = e.slice(0, -3) }
    g.insert(0, e)
    e = g.join(sym.space.thin)
  }
  if partes.len() > 1 { e + "," + partes.at(1) } else { e }
}

#let _preambulo-parcial(tiempo) = [
  Ud. deberá aprobar según la escala vigente en la FCE-UNL, obteniendo al menos el 60 % de los puntos. Consignas:
  - Registrar todos los procedimientos y/o argumentos necesarios para resolver las situaciones planteadas.
  - Resolver una actividad por página en la plantilla de Word disponible en el aula virtual.
  - Si es necesario, dejar constancia (en la página correspondiente) del inciso o actividad no resuelta con la leyenda #destacar["NO RESUELTO"].
  - Una vez finalizada la resolución en Word, se debe entregar el archivo en formato PDF en la sección de la tarea del aula virtual. El nombre del documento debe seguir el formato #destacar["APELLIDO (DNI).pdf"].
  Solo se puede disponer de lo expuesto en la pestaña #destacar[Material de consulta permitido] y cualquier _software_ instalado en la computadora.
  #if tiempo != none { align(right)[⏱ Tiempo máximo de resolución: #tiempo.] }
]

#let _preambulo-final(tiempo) = [
  Ud. deberá aprobar según la escala vigente en la FCE-UNL, obteniendo al menos el 60 % de los puntos. Consignas:
  - Solo se puede disponer de lo expuesto en la pestaña #destacar[Material de consulta permitido].
  - Resolver todo en tinta: no se corregirá nada que esté en lápiz o ilegible.
  - Registrar todos los procedimientos y/o argumentos necesarios para resolver las situaciones planteadas.
  - Resolver una actividad por hoja y rotular con letra imprenta mayúscula en cada una de ellas: #destacar["NÚMERO DE ORDEN"], #destacar["APELLIDO"], #destacar["NOMBRE"], #destacar["DNI"], #destacar["FECHA"].
  - Si es necesario, dejar constancia (en la hoja correspondiente) del inciso o ejercicio no resuelto, colocando la numeración correspondiente y la leyenda #destacar["NO RESUELTO"].
  #if tiempo != none { align(right)[⏱ Tiempo máximo de resolución: #tiempo.] }
]

#let examen(
  tipo: "parcial",        // "parcial" | "final"
  asignatura: "ie",
  numero: 1,              // número de parcial
  tema: none,             // tema (versión) del examen
  condicion: none,        // final: "regular" | "libre"
  recuperatorio: false,
  resolucion: false,      // muestra las soluciones
  comentarios: false,     // muestra los comentarios internos
  fecha: none,
  tribunal: none,
  tiempo: none,           // "120 min"
  preambulo: auto,        // auto = consignas estándar; none = sin recuadro; o contenido propio
  numeros: "coma",        // "punto": en matemática, 0.10 se muestra 0,10 (compatibilidad con parciales viejos)
  version: none,
  doc,
) = {
  assert(tipo in ("parcial", "final"), message: "tipo inválido: " + tipo)
  let resolucion = _resolucion(resolucion)
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let nombre = if tipo == "parcial" {
    let o = ordinales.at(numero - 1)
    if recuperatorio [Recuperatorio del #lower(o) parcial] else [#o parcial]
  } else [Examen final#if condicion != none [ · Condición #condicion]]
  let titulo = if resolucion [Resolución · #nombre] else { nombre }
  let corto = [#nombre#if fecha != none [ · #fecha]]
  let rot = if tipo == "parcial" [#text(size: 8pt)[PARCIAL] \ #text(size: 26pt)[#numero]] else [#text(size: 8pt)[EXAMEN] \ #text(size: 15pt)[FINAL]]

  let cabecera = {
    grid(columns: (2.4cm, 1fr), fill: (p.acento, p.primario), inset: (x: 12pt, y: 10pt), align: horizon,
      align(center, text(fill: white, weight: "bold", rot)),
      [#text(fill: p.primario-claro, weight: "bold", size: 8.5pt, tracking: 2pt, upper(a.nombre)) \
        #text(fill: white, weight: "bold", size: 16pt, titulo)
        #h(1fr) #text(fill: white, size: 10pt)[#fecha#if tema != none [ · Tema #tema]]])
    let info = ()
    if tribunal != none { info.push([*Tribunal:* #tribunal]) }
    if tiempo != none { info.push([*Tiempo:* #tiempo]) }
    if info.len() > 0 { block(above: 6pt, text(size: 9pt, fill: p.secundario, info.join(h(1fr)))) }
    if not resolucion and preambulo != none {
      let pre = if preambulo == auto { if tipo == "parcial" { _preambulo-parcial(tiempo) } else { _preambulo-final(tiempo) } } else { preambulo }
      block(fill: p.neutro-suave, stroke: (left: 4pt + p.secundario), inset: 12pt, width: 100%, above: 10pt, below: 6pt, {
        set text(size: 9.8pt)
        set list(marker: box(width: 5pt, height: 5pt, fill: p.acento, baseline: -1pt))
        pre
      })
    }
  }

  show: d => if numeros == "punto" {
    show math.equation: it => { show regex("\d+(\.\d+)?"): n => _fnum(n.text); it }
    d
  } else { d }
  _documento(a, "examen", titulo-texto(nombre), _pagina-banda(a, corto, version), none, _titulos-banda,
    cabecera, none, resolucion: resolucion, comentarios: comentarios, incisos: "letra", doc)
}
