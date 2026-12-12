// Gráficos estadísticos dibujados en Typst puro, a partir de datos.
// Todos toman los colores de la paleta activa y calculan la escala si no se indica.
#import "config.typ": tema, num
#import "paletas.typ": series

// Color de un gráfico: un rol de la paleta ("primario", "acento", "primario-medio", "secundario"...) o un color directo.
#let _color(p, x) = if type(x) == str {
  assert(x in p, message: "rol de color desconocido: " + x)
  p.at(x)
} else { x }

// ---------------------------------------------------------------------------
// Escalas
// ---------------------------------------------------------------------------

#let _paso(rango, n: 5) = {
  if rango <= 0 { return 1 }
  let crudo = rango / n
  let potencia = calc.pow(10.0, calc.floor(calc.log(crudo, base: 10)))
  let f = crudo / potencia
  let m = if f <= 1 { 1 } else if f <= 2 { 2 } else if f <= 2.5 { 2.5 } else if f <= 5 { 5 } else { 10 }
  m * potencia
}

// (mínimo, máximo, paso) "redondos" que contienen [lo, hi].
#let escala(lo, hi, paso: auto, min: auto, max: auto) = {
  let st = if paso == auto { _paso((if max == auto { hi } else { max }) - (if min == auto { lo } else { min })) } else { paso }
  let a = if min == auto { calc.floor(lo / st + 1e-9) * st } else { min }
  let b = if max == auto { calc.ceil(hi / st - 1e-9) * st } else { max }
  if b <= a { b = a + st }
  (a, b, st)
}

#let _ticks(a, b, st) = {
  let r = ()
  let val = a
  while val <= b + st * 1e-6 { r.push(calc.round(val, digits: 6)); val += st }
  r
}

#let _n(val, desde: 5) = num(calc.round(val, digits: 6), desde: desde)

// ---------------------------------------------------------------------------
// Ejes genéricos: área de trazado W x H, escala vertical (a, b, paso).
// `contenido` se dibuja con place(top + left, ...) en coordenadas del área.
// xticks: arreglo de (posición, rótulo).
// ---------------------------------------------------------------------------
#let ejes(W, H, y, contenido, xticks: (), xlab: none, ylab: none, grilla: true, miles: 5, eje-y: true) = context {
  let p = tema()
  let (a, b, st) = y
  let Y(val) = H - (val - a) / (b - a) * H
  box(width: W + 1.6cm, height: H + (if xlab == none { 0.8cm } else { 1.5cm }), inset: (left: 1.4cm, top: 0.2cm))[
    #for val in _ticks(a, b, st) {
      if grilla { place(top + left, dy: Y(val), line(length: W, stroke: 0.4pt + p.grilla)) }
      place(top + left, dx: -1.05cm, dy: Y(val) - 4.5pt, box(width: 0.95cm, align(right, text(size: 7.5pt, _n(val, desde: miles)))))
    }
    // orden de dibujo: grilla, contenido y, encima, los ejes (que el borde de las barras no los tape)
    #contenido
    #if eje-y { place(top + left, line(start: (0pt, 0pt), end: (0pt, H), stroke: 0.6pt + p.secundario)) }
    #place(top + left, line(start: (0pt, H), end: (W, H), stroke: 0.6pt + p.secundario))
    #for (x, lab) in xticks {
      place(top + left, dx: x - 1cm, dy: H + 3pt, box(width: 2cm, align(center, text(size: 7.5pt, lab))))
    }
    #if xlab != none { place(top + left, dy: H + 0.75cm, box(width: W, align(center, text(size: 8.5pt, fill: p.secundario, xlab)))) }
    #if ylab != none {
      place(top + left, dx: -1.3cm - 2.5cm, dy: H / 2 - 5pt, rotate(-90deg, reflow: false,
        box(width: 5cm, height: 10pt, align(center, text(size: 8.5pt, fill: p.secundario, ylab)))))
    }
  ]
}

// Leyenda horizontal: referencias((([Serie A], color), ...))
//   el color puede ser un rol: referencias((([Serie], "primario"), ([Tendencia], "acento")), linea: true)
#let referencias(items, linea: false) = context align(center, grid(columns: items.len() * 2, column-gutter: 6pt, align: horizon,
  ..items.map(((t, c)) => {
    let c = _color(tema(), c)
    (if linea { box(width: 12pt, height: 2.5pt, fill: c) } else { box(width: 9pt, height: 9pt, fill: c) },
    text(size: 8.5pt, t))
  }).flatten()))

// ---------------------------------------------------------------------------
// Barras verticales (simples o agrupadas)
//   barras(("A", "B", "C"), (5, 15, 50))
//   barras(cats, (5, 15), (12, 24), leyenda: ([Centro], [Norte]), ylab: [% de asociados])
// ---------------------------------------------------------------------------
#let barras(categorias, ..valores, leyenda: none, xlab: none, ylab: none,
  min: 0, max: auto, paso: auto, ancho: 12cm, alto: 4.5cm,
  etiquetas: true, dec: none, sufijo: "", colores: auto, ancho-barra: auto, temporal: false) = context {
  let p = tema()
  let S = valores.pos()
  // temporal: las series son períodos sucesivos → gradación del primario, del más claro (el más antiguo) al más oscuro
  let gradacion(n) = range(n).map(i => if n == 1 { p.primario } else {
    let t = i / (n - 1) * 100%
    color.mix((p.primario-medio, 100% - t), (p.primario, t))
  })
  let cs = if colores != auto { colores } else if temporal { gradacion(S.len()) } else { series(p) }
  let y = escala(min, calc.max(..S.flatten().filter(val => val != none)) * (if etiquetas { 1.1 } else { 1 }), paso: paso, min: min, max: max)
  let (a, b, _) = y
  let Y(val) = alto - (val - a) / (b - a) * alto
  let n = categorias.len()
  let k = S.len()
  let g = ancho / n
  let bw = if ancho-barra == auto { calc.min(g * 0.75 / k, 1.3cm) } else { ancho-barra }
  let graf = ejes(ancho, alto, y, xlab: xlab, ylab: ylab,
    xticks: categorias.enumerate().map(((i, c)) => (g * i + g / 2, c)),
    {
      for i in range(n) {
        for j in range(k) {
          let val = S.at(j).at(i)
          if val == none { continue }
          let x = g * i + g / 2 - k * bw / 2 + j * bw
          place(top + left, dx: x, dy: Y(val), rect(width: bw, height: Y(a) - Y(val), fill: cs.at(j)))
          if etiquetas {
            place(top + left, dx: x - 0.4cm, dy: Y(val) - 11pt, box(width: bw + 0.8cm, align(center, text(size: 7.5pt, num(val, dec: dec) + sufijo))))
          }
        }
      }
    })
  if leyenda != none {
    stack(dir: ttb, spacing: 4pt, referencias(leyenda.zip(cs.slice(0, k))), graf)
  } else { graf }
}

// ---------------------------------------------------------------------------
// Barras horizontales sin ejes: barras-h((("Efectivo", 62), ("Débito", 31)), sufijo: " %")
// ---------------------------------------------------------------------------
#let barras-h(datos, max: auto, ancho: 7cm, color: auto, sufijo: "", dec: none) = context {
  let p = tema()
  let c = if color == auto { p.primario-medio } else { color }
  let m = if max == auto { calc.max(..datos.map(d => d.at(1))) / 0.9 } else { max }
  table(columns: (auto, ancho), stroke: none, inset: (x: 4pt, y: 2.5pt), align: (right + horizon, left + horizon),
    ..datos.map(((t, val)) => (text(size: 8.5pt, t),
      [#box(width: val / m * ancho * 0.9, height: 9pt, fill: c) #h(3pt) #text(size: 8.5pt, num(val, dec: dec) + sufijo)])).flatten())
}

// ---------------------------------------------------------------------------
// Columnas simples sin ejes: barras-v((("1.er trim.", 38), ("2.º trim.", 52)))
// ---------------------------------------------------------------------------
#let barras-v(datos, max: auto, alto: 3cm, ancho-barra: 1.4cm, color: auto, dec: none) = context {
  let p = tema()
  let c = if color == auto { p.recurso } else { color }
  let m = if max == auto { calc.max(..datos.map(d => d.at(1))) / 0.9 } else { max }
  grid(columns: datos.len(), column-gutter: 0.6cm, align: center + bottom,
    ..datos.map(((t, val)) => stack(dir: ttb, spacing: 3pt,
      text(size: 8.5pt, num(val, dec: dec)),
      box(width: ancho-barra, height: val / m * alto, fill: c),
      line(length: ancho-barra + 0.6cm, stroke: 0.6pt + p.secundario),
      text(size: 8.5pt, t))))
}

// ---------------------------------------------------------------------------
// Bastones (variable discreta): bastones((1, 2, 3), (3, 8, 12))
// ---------------------------------------------------------------------------
#let bastones(valores, frecuencias, xlab: none, ylab: none, max: auto, paso: auto, ancho: 10cm, alto: 4.2cm) = context {
  let p = tema()
  let y = escala(0, calc.max(..frecuencias), paso: paso, min: 0, max: max)
  let (a, b, _) = y
  let Y(val) = alto - (val - a) / (b - a) * alto
  let n = valores.len()
  let X(i) = ancho * (i + 0.5) / n
  ejes(ancho, alto, y, xlab: xlab, ylab: ylab,
    xticks: valores.enumerate().map(((i, val)) => (X(i), if type(val) == content { val } else { num(val) })),
    for (i, f) in frecuencias.enumerate() {
      place(top + left, line(start: (X(i), alto), end: (X(i), Y(f)), stroke: 2pt + p.primario))
      place(top + left, dx: X(i) - 3pt, dy: Y(f) - 3pt, circle(radius: 3pt, fill: p.acento))
    })
}

// ---------------------------------------------------------------------------
// Histograma: histograma((30, 36, 42, 48), (6, 11, 18))
// densidad: true dibuja frecuencia / amplitud (para amplitudes distintas).
// ---------------------------------------------------------------------------
#let histograma(bordes, frecuencias, densidad: false, xlab: none, ylab: none,
  max: auto, paso: auto, ancho: 11cm, alto: 4.2cm, corte: auto, etiquetas: false, dec: none, relleno: auto, borde: auto, miles: 5) = context {
  let p = tema()
  let alturas = frecuencias.enumerate().map(((i, f)) => if densidad { f / (bordes.at(i + 1) - bordes.at(i)) } else { f })
  let y = escala(0, calc.max(..alturas), paso: paso, min: 0, max: max)
  let (a, b, _) = y
  let Y(val) = alto - (val - a) / (b - a) * alto
  let x0 = bordes.first()
  let x1 = bordes.last()
  let cortar = if corte == auto { x0 != 0 } else { corte }
  // con corte, el primer rectángulo se separa del eje vertical y el hueco lleva las dos barras oblicuas
  let hueco = if cortar { 0.7cm } else { 0pt }
  let X(val) = hueco + (val - x0) / (x1 - x0) * (ancho - hueco)
  ejes(ancho, alto, y, xlab: xlab, ylab: ylab, miles: miles,
    xticks: (if cortar { ((0pt, num(0)),) } else { () }) + bordes.map(val => (X(val), num(val, desde: miles))),
    {
      for (i, val) in alturas.enumerate() {
        let xa = X(bordes.at(i))
        let xb = X(bordes.at(i + 1))
        place(top + left, dx: xa, dy: Y(val), rect(width: xb - xa, height: alto - Y(val), fill: if relleno == auto { p.primario } else { _color(p, relleno) }, stroke: 0.8pt + (if borde == auto { white } else { _color(p, borde) })))
        if etiquetas { place(top + left, dx: xa, dy: Y(val) - 11pt, box(width: xb - xa, align(center, text(size: 7.5pt, num(frecuencias.at(i), dec: dec))))) }
      }
      if cortar {
        for dx in (hueco / 2 - 0.08cm, hueco / 2 + 0.08cm) {
          place(top + left, line(start: (dx - 2pt, alto + 5pt), end: (dx + 4pt, alto - 5pt), stroke: 1pt + p.tinta))
        }
      }
    })
}

// ---------------------------------------------------------------------------
// Líneas (series de tiempo)
//   lineas(("2020", "2021", "2022"), (10, 12, 15), (none, 11, 13), leyenda: ([Serie], [Tendencia]))
// Cada serie puede ser un arreglo o un diccionario (v: valores, color:, grosor:, trazo:, puntos:).
// Los valores none cortan la línea. sombra: (i0, i1) sombrea un tramo de períodos.
// ---------------------------------------------------------------------------
#let lineas(etiquetas, ..valores, leyenda: none, xlab: none, ylab: none,
  min: auto, max: auto, paso: auto, cada: 1, sombra: none, puntos: true,
  ancho: 12cm, alto: 4.5cm, colores: auto, grosor: 1.6pt, radio: 2.2pt, miles: 5, eje-y: true) = context {
  let p = tema()
  let cs = if colores == auto { series(p) } else { colores.map(x => _color(p, x)) }
  let S = valores.pos().enumerate().map(((j, s)) => {
    let d = if type(s) == dictionary { s } else { (v: s) }
    let c = _color(p, d.at("color", default: cs.at(j)))
    let g = d.at("grosor", default: grosor)
    // trazo: un stroke o un diccionario; su paint puede ser un rol, y si falta se usa el color de la serie
    let t = d.at("trazo", default: none)
    let t = if t == none { g + c } else if type(t) == dictionary { t + (paint: _color(p, t.at("paint", default: c))) } else { t }
    (v: d.v, color: c, trazo: t, puntos: d.at("puntos", default: puntos))
  })
  let todos = S.map(s => s.v).flatten().filter(val => val != none)
  let y = escala(calc.min(..todos), calc.max(..todos), paso: paso, min: min, max: max)
  let (a, b, _) = y
  let Y(val) = alto - (val - a) / (b - a) * alto
  let n = etiquetas.len()
  let X(i) = (i + 0.5) / n * ancho
  let graf = ejes(ancho, alto, y, xlab: xlab, ylab: ylab, miles: miles, eje-y: eje-y,
    xticks: etiquetas.enumerate().filter(((i, _)) => calc.rem(i, cada) == 0).map(((i, l)) => (X(i), l)),
    {
      if sombra != none {
        let (i0, i1) = sombra
        place(top + left, dx: X(i0) - ancho / n / 2, box(width: (i1 - i0 + 1) * ancho / n, height: alto, fill: p.lectura-suave))
      }
      for s in S {
        let c = s.color
        for i in range(s.v.len() - 1) {
          let (u, w) = (s.v.at(i), s.v.at(i + 1))
          if u != none and w != none { place(top + left, line(start: (X(i), Y(u)), end: (X(i + 1), Y(w)), stroke: s.trazo)) }
        }
        if s.puntos { for (i, val) in s.v.enumerate() { if val != none { place(top + left, dx: X(i) - radio, dy: Y(val) - radio, circle(radius: radio, fill: c)) } } }
      }
    })
  if leyenda != none {
    stack(dir: ttb, spacing: 4pt, graf, referencias(leyenda.zip(S.map(s => s.color)), linea: true))
  } else { graf }
}

// ---------------------------------------------------------------------------
// Dispersión con recta opcional: dispersion(((2, 22), (4, 20)), recta: (18.5, 1.6))
// recta: (a, b) para y = a + b x.  cero: línea horizontal en y = 0 (residuos).
// residuos: true (con recta) une cada punto con la recta mediante un segmento vertical: el error e_i.
// ---------------------------------------------------------------------------
#let dispersion(puntos, recta: none, cero: false, residuos: false, xlab: none, ylab: none,
  xmin: auto, xmax: auto, xpaso: auto, ymin: auto, ymax: auto, ypaso: auto,
  ancho: 10cm, alto: 5cm, radio: 2.6pt) = context {
  let p = tema()
  let xs = puntos.map(q => q.at(0))
  let ys = puntos.map(q => q.at(1))
  let (xa, xb, xs-paso) = escala(calc.min(..xs), calc.max(..xs), paso: xpaso, min: xmin, max: xmax)
  let y = escala(calc.min(..ys, if cero { 0 } else { calc.min(..ys) }), calc.max(..ys), paso: ypaso, min: ymin, max: ymax)
  let (a, b, _) = y
  let X(val) = (val - xa) / (xb - xa) * ancho
  let Y(val) = alto - (val - a) / (b - a) * alto
  ejes(ancho, alto, y, xlab: xlab, ylab: ylab,
    xticks: _ticks(xa, xb, xs-paso).map(val => (X(val), _n(val))),
    {
      if cero { place(top + left, line(start: (0pt, Y(0)), end: (ancho, Y(0)), stroke: (paint: p.acento, thickness: 1pt, dash: "dashed"))) }
      if recta != none {
        let (r0, r1) = recta
        place(top + left, line(start: (X(xa), Y(r0 + r1 * xa)), end: (X(xb), Y(r0 + r1 * xb)), stroke: 1.3pt + p.acento))
        if residuos {
          for (x, yy) in puntos {
            place(top + left, line(start: (X(x), Y(yy)), end: (X(x), Y(r0 + r1 * x)), stroke: 1.1pt + p.secundario))
          }
        }
      }
      for (x, yy) in puntos { place(top + left, dx: X(x) - radio, dy: Y(yy) - radio, circle(radius: radio, fill: p.primario)) }
    })
}

// ---------------------------------------------------------------------------
// Diagrama de caja: caja-bigotes(2, 5, 7, 11, 15, atipicos: (24,), extremos: (38,))
// ---------------------------------------------------------------------------
//   referencias: true agrega debajo «○ valor alejado · × valor muy alejado» (por defecto no: se explica en el texto)
//   rotulos: true nombra cada parte (extremos de las colas, Q1, Me, Q3, las colas y cada atípico), para ilustrar el diagrama;
//            también acepta cinco contenidos propios (extremo izquierdo, Q1, Me, Q3, extremo derecho).
//   eje: false quita la escala (diagramas ilustrativos sin datos).
#let caja-bigotes(minimo, q1, mediana, q3, maximo, atipicos: (), extremos: (),
  desde: auto, hasta: auto, paso: auto, xlab: none, ancho: 12cm, color-mediana: auto, referencias: false,
  rotulos: false, eje: true) = context {
  let p = tema()
  let todos = (minimo, maximo) + atipicos + extremos
  let (xa, xb, st) = escala(calc.min(..todos), calc.max(..todos), paso: paso, min: desde, max: hasta)
  let X(val) = (val - xa) / (xb - xa) * ancho
  let arriba = if rotulos != false { 0.55cm } else { 0cm }
  let yc = arriba + 0.9cm
  let hb = 0.5cm
  let tr = 1.2pt + p.primario
  let alejado = circle(radius: 4pt, fill: white, stroke: 1.4pt + p.acento)
  let muy-alejado = box(width: 8pt, height: 8pt, {
    place(line(start: (0pt, 0pt), end: (8pt, 8pt), stroke: 1.8pt + p.acento))
    place(line(start: (0pt, 8pt), end: (8pt, 0pt), stroke: 1.8pt + p.acento))
  })
  let refs = if referencias == auto { atipicos.len() + extremos.len() > 0 } else { referencias }
  let ye = arriba + 1.6cm                                  // línea de la escala
  let yl = if eje { ye + 0.55cm } else { ye }               // rótulo del eje
  let yr = (if xlab != none { yl + 0.5cm } else { yl }) + 0.05cm   // referencias
  let alto = (if refs { yr + 0.5cm } else if xlab != none { yl + 0.45cm } else { yl })
  let et(x, dy, cuerpo) = place(top + left, dx: x - 1.5cm, dy: dy, box(width: 3cm, align(center, text(size: 8pt, fill: p.secundario, cuerpo))))
  box(width: ancho + 0.6cm, height: alto, inset: (left: 0.3cm, top: 0.1cm))[
    #place(top + left, dx: X(q1), dy: yc - hb / 2, rect(width: X(q3) - X(q1), height: hb, stroke: 1.4pt + p.primario))
    #place(top + left, line(start: (X(mediana), yc - hb / 2), end: (X(mediana), yc + hb / 2), stroke: 2pt + (if color-mediana == auto { p.primario } else { _color(p, color-mediana) })))
    #place(top + left, line(start: (X(minimo), yc), end: (X(q1), yc), stroke: tr))
    #place(top + left, line(start: (X(q3), yc), end: (X(maximo), yc), stroke: tr))
    #for val in (minimo, maximo) { place(top + left, line(start: (X(val), yc - 0.15cm), end: (X(val), yc + 0.15cm), stroke: tr)) }
    #for val in atipicos { place(top + left, dx: X(val) - 4pt, dy: yc - 4pt, alejado) }
    #for val in extremos { place(top + left, dx: X(val) - 4pt, dy: yc - 4pt, muy-alejado) }
    #if rotulos != false {
      let izq = if atipicos.any(v => v < q1) or extremos.any(v => v < q1) { [menor valor no atípico] } else { [mínimo] }
      let der = if atipicos.any(v => v > q3) or extremos.any(v => v > q3) { [mayor valor no atípico] } else { [máximo] }
      let r = if rotulos == true { (izq, $Q_1$, $upright("Me")$, $Q_3$, der) } else { rotulos }
      // Q1, Me y Q3 arriba de la caja; los extremos de las colas, debajo; «cola», arriba de cada cola
      let ya = yc - hb / 2 - 0.45cm
      for (val, t) in ((q1, r.at(1)), (mediana, r.at(2)), (q3, r.at(3))) { et(X(val), ya, t) }
      for (val, t) in ((minimo, r.at(0)), (maximo, r.at(4))) { et(X(val), yc + 0.22cm, t) }
      if rotulos == true {
        et((X(minimo) + X(q1)) / 2, yc - 0.42cm, [cola])
        et((X(q3) + X(maximo)) / 2, yc - 0.42cm, [cola])
        for val in atipicos { et(X(val), yc - 0.42cm, [valor alejado]) }
        for val in extremos { et(X(val), yc - 0.42cm, [valor muy alejado]) }
      }
    }
    #if eje {
      place(top + left, dy: ye, line(length: ancho, stroke: 0.6pt + p.secundario))
      for val in _ticks(xa, xb, st) {
        place(top + left, line(start: (X(val), ye), end: (X(val), ye + 0.1cm), stroke: 0.6pt + p.secundario))
        place(top + left, dx: X(val) - 0.5cm, dy: ye + 0.15cm, box(width: 1cm, align(center, text(size: 7.5pt, _n(val)))))
      }
    }
    #if xlab != none { place(top + left, dy: yl, box(width: ancho, align(center, text(size: 8.5pt, fill: p.secundario, xlab)))) }
    #if refs {
      let item(s, t) = box[#box(baseline: 1.5pt, s) #h(3pt) #t]
      place(top + left, dy: yr, box(width: ancho, align(center, text(size: 8pt, fill: p.secundario,
        [#item(alejado)[valor alejado] #h(14pt) #item(muy-alejado)[valor muy alejado]]))))
    }
  ]
}

// ---------------------------------------------------------------------------
// Partición del lote ordenado (para ilustrar percentiles, cuartiles y deciles):
//   particion((25, 25, 25, 25), cortes: ($Q_1$, $Me$, $Q_3$), extremos: ($x_((1))$, $x_((n))$))
// partes: proporción de datos de cada tramo (se rotula «25 %» salvo que se den rotulos:).
// cortes: rótulos de los valores que separan los tramos, arriba de la barra.
// extremos: rótulos debajo de los dos extremos (menor y mayor dato).
// ---------------------------------------------------------------------------
#let particion(partes, cortes: (), extremos: none, rotulos: auto, ancho: 12cm, alto: 0.7cm) = context {
  let p = tema()
  let total = partes.sum()
  let bordes = (0pt,)
  for v in partes { bordes.push(bordes.last() + v / total * ancho) }
  let rs = if rotulos == auto { partes.map(v => [#num(v) % de los datos]) } else { rotulos }
  let y0 = if cortes.len() > 0 { 0.5cm } else { 0cm }
  let abajo = if extremos != none { 0.5cm } else { 0.05cm }
  box(width: ancho + 1cm, height: y0 + alto + abajo, inset: (left: 0.5cm))[
    #for (i, v) in partes.enumerate() {
      place(top + left, dx: bordes.at(i), dy: y0, rect(width: bordes.at(i + 1) - bordes.at(i), height: alto,
        fill: if calc.rem(i, 2) == 0 { p.primario-suave } else { p.neutro-suave }, stroke: 0.6pt + p.primario,
        align(center + horizon, text(size: 8pt, fill: p.tinta, rs.at(i)))))
    }
    #for (i, c) in cortes.enumerate() {
      let x = bordes.at(i + 1)
      place(top + left, line(start: (x, y0 - 0.12cm), end: (x, y0 + alto + 0.05cm), stroke: 1.6pt + p.acento))
      place(top + left, dx: x - 1.5cm, dy: 0cm, box(width: 3cm, align(center, text(size: 8.5pt, fill: p.acento, c))))
    }
    #if extremos != none {
      for (x, t) in ((0pt, extremos.at(0)), (ancho, extremos.at(1))) {
        place(top + left, dx: x - 1.5cm, dy: y0 + alto + 0.1cm, box(width: 3cm, align(center, text(size: 8pt, fill: p.secundario, t))))
      }
    }
  ]
}

// ---------------------------------------------------------------------------
// Torta con tabla de referencias: torta((("Efectivo", 45), ("Débito", 30)))
// Cada dato puede llevar un tercer elemento con su color. Los valores se rotulan con `sufijo`.
// ---------------------------------------------------------------------------
#let torta(datos, radio: 1.5cm, sufijo: " %", dec: none, colores: auto) = context {
  let p = tema()
  let cs = if colores == auto { series(p) } else { colores.map(x => _color(p, x)) }
  let total = datos.map(d => d.at(1)).sum()
  let ini = 0deg
  let porciones = ()
  let cs = datos.enumerate().map(((i, d)) => if d.len() > 2 { _color(p, d.at(2)) } else { cs.at(i) })
  for (i, (nombre, valor, ..)) in datos.enumerate() {
    let fin = ini + valor / total * 360deg
    let pts = ((radio, radio),)
    let n = calc.max(3, int(valor / total * 90))
    for k in range(n + 1) {
      let a = ini + (fin - ini) * k / n
      pts.push((radio + radio * calc.sin(a), radio - radio * calc.cos(a)))
    }
    porciones.push(place(top + left, polygon(fill: cs.at(i), stroke: 0.8pt + white, ..pts)))
    ini = fin
  }
  grid(columns: (2 * radio + 0.8cm, auto), align: horizon,
    box(width: 2 * radio, height: 2 * radio, porciones.join()),
    table(columns: 3, stroke: none, inset: (x: 4pt, y: 3pt), align: (center, left, right),
      ..datos.enumerate().map(((i, (nombre, valor, ..))) => (box(width: 8pt, height: 8pt, fill: cs.at(i)), text(size: 9pt, nombre), text(size: 9pt, num(valor, dec: dec) + sufijo))).flatten()))
}

// ---------------------------------------------------------------------------
// Curva de Lorenz: lorenz((0, .2, .4, .6, .8, 1), (0, .05, .15, .30, .52, 1))
// ---------------------------------------------------------------------------
#let lorenz(p-acum, q-acum, xlab: [Proporción acumulada de hogares], ylab: [Proporción acumulada del ingreso],
  lado: 5.6cm, rotulos: true) = context {
  let p = tema()
  let S = lado
  let pts = p-acum.zip(q-acum).map(((x, y)) => (x * S, S - y * S))
  box(width: S + 2cm, height: S + 1.4cm, inset: (left: 1.4cm, top: 0.2cm))[
    #for val in (0, 0.2, 0.4, 0.6, 0.8, 1) {
      place(top + left, dy: S - val * S, line(length: S, stroke: 0.4pt + p.grilla))
      place(top + left, dx: -0.75cm, dy: S - val * S - 4.5pt, box(width: 0.6cm, align(right, text(size: 7.5pt, num(val)))))
      place(top + left, dx: val * S - 0.4cm, dy: S + 3pt, box(width: 0.8cm, align(center, text(size: 7.5pt, num(val)))))
    }
    #place(top + left, polygon(fill: p.acento-suave, stroke: none, ..pts, (S, 0pt)))
    #place(top + left, line(start: (0pt, S), end: (S, 0pt), stroke: 1pt + p.secundario))
    #place(top + left, curve(stroke: 1.8pt + p.acento, curve.move(pts.first()), ..pts.slice(1).map(q => curve.line(q))))
    #for (x, y) in pts { place(top + left, dx: x - 2.5pt, dy: y - 2.5pt, circle(radius: 2.5pt, fill: p.acento)) }
    #place(top + left, line(start: (0pt, 0pt), end: (0pt, S), stroke: 0.6pt + p.secundario))
    #place(top + left, line(start: (0pt, S), end: (S, S), stroke: 0.6pt + p.secundario))
    #if rotulos {
      place(top + left, dx: 0.45 * S, dy: 0.42 * S, text(size: 9pt, weight: "bold", fill: p.acento)[A])
      place(top + left, dx: 0.7 * S, dy: 0.82 * S, text(size: 9pt, weight: "bold", fill: p.primario)[B])
    }
    #place(top + left, dy: S + 0.55cm, box(width: S, align(center, text(size: 8.5pt, fill: p.secundario, xlab))))
    #place(top + left, dx: -1.1cm - 2.5cm, dy: S / 2 - 5pt, rotate(-90deg, reflow: false, box(width: 5cm, height: 10pt, align(center, text(size: 8.5pt, fill: p.secundario, ylab)))))
  ]
}

// ---------------------------------------------------------------------------
// Barras bidireccionales (variaciones positivas y negativas)
//   bidireccional(("Básico", "Superior", "Total"), (7.7, -22.3, -3.7), xlab: [Variación (%)])
// La última categoría llamada "Total" va en negrita.
// ---------------------------------------------------------------------------
#let bidireccional(categorias, valores, xlab: none, desde: auto, hasta: auto, paso: auto,
  ancho: 9cm, rotulo: 2.2cm, sufijo: " %", dec: 1) = context {
  let p = tema()
  let (xa, xb, st) = escala(calc.min(0, ..valores), calc.max(0, ..valores), paso: paso, min: desde, max: hasta)
  let X(val) = (val - xa) / (xb - xa) * ancho
  let L = rotulo
  let rh = 0.75cm
  let H = rh * categorias.len()
  box(width: L + ancho + 0.4cm, height: H + 1.3cm)[
    #for val in _ticks(xa, xb, st) {
      place(top + left, dx: L + X(val), line(start: (0pt, 0pt), end: (0pt, H), stroke: 0.4pt + p.grilla))
      place(top + left, dx: L + X(val) - 0.5cm, dy: H + 3pt, box(width: 1cm, align(center, text(size: 7.5pt, _n(val)))))
    }
    #for (i, (k, val)) in categorias.zip(valores).enumerate() {
      let y = rh * i + 0.15cm
      let x1 = calc.min(X(0), X(val))
      let x2 = calc.max(X(0), X(val))
      let total = type(k) == str and k == "Total"
      place(top + left, dy: y + 0.1cm, box(width: L - 0.2cm, align(right, text(size: 8.5pt, weight: if total { "bold" } else { "regular" }, k))))
      place(top + left, dx: L + x1, dy: y, rect(width: x2 - x1, height: 0.45cm, fill: if val >= 0 { p.primario } else { p.acento }))
      let rotulo-valor = (if val > 0 { "+" } else { "" }) + num(val, dec: dec) + sufijo
      let lx = if val >= 0 { L + x2 + 3pt } else { L + x1 - 1.25cm }
      place(top + left, dx: lx, dy: y + 0.08cm, box(width: 1.2cm, align(if val >= 0 { left } else { right }, text(size: 7.5pt, rotulo-valor))))
    }
    #place(top + left, dx: L + X(0), line(start: (0pt, 0pt), end: (0pt, H), stroke: 1pt + p.tinta))
    #if xlab != none { place(top + left, dx: L, dy: H + 0.6cm, box(width: ancho, align(center, text(size: 8.5pt, fill: p.secundario, xlab)))) }
  ]
}

// ---------------------------------------------------------------------------
// Curva normal estándar con un tramo sombreado (en unidades z).
//   normal(desde: -1.6, hasta: 1.6)   normal(desde: 1.2)  (cola derecha)
// ---------------------------------------------------------------------------
#let normal(desde: none, hasta: none, ancho: 8cm, alto: 3cm, trazo: auto, relleno: auto, eje: auto, media: true) = context {
  let p = tema()
  let tr = if trazo == auto { p.primario } else { trazo }
  let rl = if relleno == auto { p.acento.transparentize(25%) } else { relleno }
  let ej = if eje == auto { p.secundario } else { eje }
  let n = 80
  let f(x) = calc.exp(-x * x / 2)
  let base = alto * 0.92
  let X(x) = (x + 3.2) / 6.4 * ancho
  let Y(x) = base - f(x) * alto * 0.82
  let xs = range(n + 1).map(i => -3.2 + 6.4 * i / n)
  box(width: ancho, height: alto)[
    #if desde != none or hasta != none {
      let a = if desde == none { -3.2 } else { desde }
      let b = if hasta == none { 3.2 } else { hasta }
      let sh = (a,) + xs.filter(x => x > a and x < b) + (b,)
      place(polygon(fill: rl, stroke: none, (X(a), base), ..sh.map(x => (X(x), Y(x))), (X(b), base)))
    }
    #place(curve(stroke: 2pt + tr, curve.move((X(-3.2), Y(-3.2))), ..xs.slice(1).map(x => curve.line((X(x), Y(x))))))
    #place(line(start: (0pt, base), end: (ancho, base), stroke: 0.8pt + ej))
    #if media { place(line(start: (X(0), alto * 0.06), end: (X(0), base), stroke: (paint: ej, thickness: 0.8pt, dash: "dashed"))) }
  ]
}
