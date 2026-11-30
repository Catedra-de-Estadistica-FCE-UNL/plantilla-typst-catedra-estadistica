// Banner 900 x 300 pt para el aula virtual. Es una página completa: usar solo en un archivo propio.
//   #banner(asignatura: "ei", numero: 1, titulo: [...], detalle: [...],
//     datos: (([COEF. DE GINI], [0,621]), ([VARIACIÓN REAL], [▲ 8,8 %], true)),
//     graficos: ("histograma", "lorenz"))
#import "config.typ": fuentes
#import "asignaturas.typ": resolver-asignatura
#import "graficos.typ": normal

#let _mini(tipo, p, w, h) = {
  let blanco = white
  if type(tipo) == content { return tipo }
  if tipo in ("normal", "cola") {
    box(width: w, height: h)[
      #normal(desde: if tipo == "cola" { 1.2 } else { -1.6 }, hasta: if tipo == "cola" { none } else { 1.6 },
        ancho: w, alto: h, trazo: blanco, relleno: p.acento.transparentize(if tipo == "cola" { 15% } else { 25% }), eje: blanco.transparentize(40%))
      #if tipo == "cola" {
        place(top + left, dx: w / 2 - 6pt, dy: h * 0.92, text(9pt, fill: blanco.transparentize(30%))[μ])
        place(top + left, dx: w * 0.77, dy: h * 0.5, text(10pt, weight: "bold", fill: p.acento)[P(X > x)])
      }]
  } else if tipo == "columnas" {
    let hs = (32, 55, 41, 78, 63, 90)
    align(bottom + center, stack(dir: ltr, spacing: 7pt, ..hs.map(v => align(bottom, rect(width: 9pt, height: v * 1pt, radius: (top: 2pt),
      fill: if v == 90 { p.acento } else { blanco.transparentize(25%) })))))
  } else if tipo == "tendencia" {
    let pts = ((0, 70), (17, 58), (34, 64), (51, 42), (68, 48), (85, 26), (102, 14)).map(((x, y)) => (x * 1pt, y * 1pt))
    box(width: w, height: h)[
      #place(curve(stroke: 2.2pt + blanco, curve.move(pts.first()), ..pts.slice(1).map(q => curve.line(q))))
      #place(dx: 99pt, dy: 11pt, circle(radius: 3.5pt, fill: p.acento))
      #place(line(start: (0pt, 74pt), end: (104pt, 20pt), stroke: (paint: blanco.transparentize(50%), thickness: 1pt, dash: "dashed")))]
  } else if tipo == "histograma" {
    let hs = (48, 90, 70, 44, 26, 14, 8)
    let m = calc.max(..hs)
    align(bottom, stack(dir: ltr, ..hs.map(v => align(bottom, rect(width: w / hs.len(), height: v / m * h * 0.9,
      stroke: 0.6pt + p.primario, fill: if v == m { p.acento } else { blanco.transparentize(25%) })))))
  } else if tipo == "lorenz" {
    let pts = ((0, 1), (0.2, 0.97), (0.4, 0.91), (0.6, 0.8), (0.8, 0.62), (1, 0)).map(((x, y)) => (x * w, y * h))
    box(width: w, height: h)[
      #place(line(start: (0pt, h), end: (w, 0pt), stroke: (paint: blanco.transparentize(50%), thickness: 1pt, dash: "dashed")))
      #place(curve(stroke: 2.2pt + blanco, curve.move(pts.first()), ..pts.slice(1).map(q => curve.line(q))))
      #place(dx: 0.74 * w - 3.5pt, dy: 0.58 * h, circle(radius: 3.5pt, fill: p.acento))]
  } else if tipo == "dispersion" {
    let pts = ((0.1, 0.8), (0.2, 0.7), (0.3, 0.72), (0.4, 0.55), (0.5, 0.5), (0.6, 0.42), (0.7, 0.4), (0.8, 0.25), (0.9, 0.2))
    box(width: w, height: h)[
      #place(line(start: (0pt, 0.85 * h), end: (w, 0.12 * h), stroke: (paint: p.acento, thickness: 1.5pt)))
      #for (x, y) in pts { place(dx: x * w - 3pt, dy: (1 - y) * h - 3pt, circle(radius: 3pt, fill: blanco)) }]
  } else { panic("gráfico de banner desconocido: " + tipo) }
}

#let banner(
  asignatura: "ea",
  sigla: "AATD",
  numero: 1,
  titulo: [],                         // línea principal debajo de la sigla
  detalle: none,                      // línea secundaria
  seccion: [Actividades evaluativas], // rótulo superior
  boton: [Ir a la consigna →],        // none = sin botón
  datos: (),                          // fila superior: ((rótulo, valor), ...) o ((rótulo, valor, true),) para resaltar
  graficos: (),                       // fila inferior: "normal" | "cola" | "histograma" | "lorenz" | "dispersion" | contenido
) = {
  let a = resolver-asignatura(asignatura)
  let p = a.paleta
  let tile(w, h, body) = box(width: w, height: h, radius: 5pt, fill: white.transparentize(88%),
    stroke: 0.8pt + white.transparentize(70%), inset: 9pt, body)
  let ancho(n) = if n == 1 { 250pt } else { 120pt }
  page(width: 900pt, height: 300pt, margin: 0pt, header: none, footer: none, background: none,
    fill: gradient.linear(p.primario, p.primario-oscuro, angle: 20deg))[
    #set text(font: fuentes, fill: white, hyphenate: false)
    #set par(justify: false)
    #place(top + left, dx: 400pt, dy: -60pt, text(330pt, weight: "black", fill: white.transparentize(95%), str(numero)))
    #place(top + left, dx: 590pt, dy: 52pt, stack(dir: ttb, spacing: 10pt,
      if datos.len() > 0 { stack(dir: ltr, spacing: 10pt, ..datos.map(d => tile(ancho(datos.len()), 58pt)[
        #text(8pt, tracking: 1pt, fill: white.transparentize(30%), d.at(0)) \
        #text(if datos.len() == 1 { 15pt } else { 20pt }, weight: "bold", fill: if d.len() > 2 and d.at(2) { p.acento } else { white }, d.at(1))])) },
      if graficos.len() > 0 { stack(dir: ltr, spacing: 10pt, ..graficos.map(g => {
        let w = ancho(graficos.len())
        tile(w, 120pt, _mini(g, p, w - 18pt, 100pt))
      })) },
    ))
    #place(top + left, dx: 48pt, dy: 38pt)[
      #text(11pt, weight: "bold", tracking: 3.2pt, upper(a.banner))
      #v(6pt)
      #text(10.5pt, tracking: 2pt, fill: white.transparentize(25%), upper(seccion))]
    #place(top + left, dx: 46pt, dy: 92pt, text(62pt, weight: "bold")[#sigla #numero])
    #place(top + left, dx: 48pt, dy: 160pt, block(width: 520pt)[
      #rect(width: 56pt, height: 3.5pt, fill: p.acento)
      #v(4pt)
      #text(17pt, weight: "semibold", titulo)
      #if detalle != none { v(-6pt); text(12.5pt, fill: white.transparentize(20%), detalle) }])
    #if boton != none {
      place(top + left, dx: 48pt, dy: 240pt, box(fill: p.acento, radius: 14pt, inset: (x: 16pt, y: 7pt), text(13pt, weight: "bold", boton)))
    }
  ]
}
