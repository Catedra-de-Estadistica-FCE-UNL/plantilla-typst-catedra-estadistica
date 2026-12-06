#import "config.typ": tema
#import "bloques.typ": rol

// ---------------------------------------------------------------------------
// Conversaciones con un bot de Telegram y réplicas de planillas (manuales y guías)
// ---------------------------------------------------------------------------

// Mensajes de una conversación. Se pasan a `chat(...)`.
//   bot([Texto del bot], botones: (([Hoy], [Mañana]), [Otro día]))  → botones debajo, por filas
//   vos[/suspender]                                                  → lo que escribe quien usa el bot
//   toque[Se corre]                                                  → toca un botón (no es un mensaje)
//   aclaracion[…]                                                       → aclaración en medio de la conversación
#let bot(cuerpo, botones: ()) = (tipo: "bot", cuerpo: cuerpo, botones: botones)
#let vos(cuerpo) = (tipo: "vos", cuerpo: cuerpo)
#let toque(cuerpo) = (tipo: "toque", cuerpo: cuerpo)
#let aclaracion(cuerpo) = (tipo: "aclaracion", cuerpo: cuerpo)

// Botón de un teclado de Telegram (debajo de un mensaje del bot).
#let _boton-chat(p, t) = box(width: 100%, fill: p.secundario.lighten(82%), radius: 4pt, inset: (x: 6pt, y: 5pt),
  align(center, text(size: 0.92em, weight: "bold", fill: p.primario-oscuro, t)))

#let _teclado(p, filas) = {
  let filas = filas.map(f => if type(f) == array { f } else { (f,) })
  stack(dir: ttb, spacing: 3pt, ..filas.map(f =>
    grid(columns: (1fr,) * f.len(), column-gutter: 3pt, ..f.map(t => _boton-chat(p, t)))))
}

// Globo del ancho del texto (hasta el 82 % de la conversación). Es un block, no un box, para que
// los párrafos de un mensaje largo conserven su separación.
#let _globo-ajustado(cuerpo, ..estilo) = layout(disp => {
  let maximo = disp.width * 82%
  let ancho = calc.min(maximo, measure(cuerpo, width: maximo - 18pt).width + 18pt)
  block(width: ancho, inset: (x: 9pt, y: 7pt), above: 0pt, below: 0pt, ..estilo, cuerpo)
})

#let _globo(p, m) = {
  if m.tipo == "bot" {
    block(width: 82%, above: 0pt, below: 0pt, {
      _globo-ajustado(m.cuerpo, fill: white, radius: (top-left: 2pt, rest: 8pt), stroke: 0.4pt + p.linea)
      if m.botones.len() > 0 { block(above: 3pt, below: 0pt, _teclado(p, m.botones)) }
    })
  } else if m.tipo == "vos" {
    align(right, _globo-ajustado(align(left, m.cuerpo), fill: p.primario-suave, radius: (top-right: 2pt, rest: 8pt),
      stroke: 0.4pt + p.primario-claro))
  } else if m.tipo == "toque" {
    align(right, text(size: 0.88em, fill: p.secundario)[toca #box(fill: p.secundario.lighten(82%), radius: 3pt,
      inset: (x: 4pt), outset: (y: 2pt), text(weight: "bold", fill: p.primario-oscuro, m.cuerpo))])
  } else {
    align(center, block(width: 88%, text(size: 0.88em, style: "italic", fill: p.secundario, m.cuerpo)))
  }
}

// Conversación con un bot de Telegram, con los mensajes en globos.
//   chat(titulo: [Bot de profes], vos[/suspender], bot([¿En qué materia…?], botones: ([LA], [E1])), toque[LA], …)
//   titulo: nombre del bot en la barra de arriba (none: sin barra). ancho: 100 % por defecto.
//   partir: true permite cortar una conversación larga entre páginas.
#let chat(..mensajes, titulo: none, ancho: 100%, tam: 8.8pt, partir: false) = context {
  let p = tema()
  set text(size: tam)
  set par(justify: false, leading: 0.5em, spacing: 1.1em)
  set list(spacing: 0.45em, indent: 2pt)
  block(breakable: partir, width: ancho, radius: 6pt, clip: true, stroke: 0.6pt + p.secundario.lighten(65%), above: 10pt, below: 10pt)[
    #if titulo != none {
      block(width: 100%, fill: p.primario, inset: (x: 10pt, y: 6pt), below: 0pt,
        grid(columns: (auto, 1fr), column-gutter: 7pt, align: horizon,
          circle(radius: 7pt, fill: p.primario-claro, align(center + horizon, text(size: 7pt, weight: "bold", fill: p.primario-oscuro)[B])),
          text(weight: "bold", fill: white, titulo)))
    }
    #block(width: 100%, fill: p.neutro-suave, inset: (x: 9pt, y: 9pt), above: 0pt, below: 0pt,
      stack(dir: ttb, spacing: 6pt, ..mensajes.pos().map(m => _globo(p, m))))
  ]
}

// Valor de una lista desplegable de Google Sheets dentro del texto: «Estado #opcion[Clase]».
#let opcion(t) = context {
  let p = tema()
  box(fill: p.primario-suave, radius: 8pt, inset: (x: 6pt), outset: (y: 2.5pt),
    text(size: 0.88em, fill: p.primario-oscuro, weight: "bold")[#t #text(size: 0.8em)[▾]])
}

// Réplica de una hoja de Google Sheets: letras de columna, números de fila y encabezado.
//   planilla(([Fecha], [Estado], [N° de clase]), ([lun 15/03/2027], [Clase], [1]), …,
//     grises: (2,), marcar: (1,), desde: 2)
//   grises: columnas (desde 0) que se calculan solas (fondo gris, texto atenuado).
//   marcar: filas (desde 0, sin contar el encabezado) que se resaltan con el acento;
//     también pares (fila, rol) para elegir el color: marcar: ((1, "acento"), (3, "ok")).
//   desde: número de la primera fila de datos (la del encabezado es desde − 1).
//   primera-letra: letra de la primera columna (por si se muestra una parte de la hoja).
//   letras: las letras de cada columna, cuando se muestran columnas salteadas: ("A", "D", "E", "G").
#let planilla(encabezado, ..filas, grises: (), marcar: (), desde: 2, primera-letra: "A", letras: auto,
  columnas: auto, tam: 8pt, ancho: 100%, partir: false) = context {
  let p = tema()
  let filas = filas.pos()
  let n = encabezado.len()
  let marcas = marcar.map(m => if type(m) == array { (str(m.at(0)), m.at(1)) } else { (str(m), "acento") }).to-dict()
  let letra(i) = if letras != auto { letras.at(i) } else { str.from-unicode(primera-letra.to-unicode() + i) }
  let gris-fondo = p.secundario.lighten(86%)
  let fondo(x, y) = {
    if x == 0 or y == 0 { return p.neutro-suave }
    let i = y - 2
    if i >= 0 and str(i) in marcas { return rol(p, marcas.at(str(i))).at(1) }
    if x - 1 in grises and y >= 1 { return gris-fondo }
    white
  }
  let celda(x, y, t) = {
    let i = y - 2
    if y == 1 { text(weight: "bold", fill: p.tinta, t) }
    else if x - 1 in grises { text(fill: p.secundario, t) }
    else if i >= 0 and str(i) in marcas { text(weight: "bold", fill: rol(p, marcas.at(str(i))).at(0).darken(20%), t) }
    else { t }
  }
  let rotulo(t) = text(size: 0.85em, fill: p.secundario, t)
  set text(size: tam)
  set par(justify: false, leading: 0.4em)
  block(breakable: partir, width: ancho, above: 10pt, below: 10pt,
    table(
      columns: (auto,) + if columnas == auto { (auto,) * n } else { columnas },
      inset: (x: 5pt, y: 4pt),
      align: (x, y) => if x == 0 or y == 0 { center + horizon } else { left + horizon },
      stroke: 0.4pt + p.linea,
      fill: fondo,
      table.header(rotulo[], ..range(n).map(i => rotulo(letra(i))),
        rotulo(str(desde - 1)), ..encabezado.enumerate().map(((x, t)) => celda(x + 1, 1, t))),
      ..filas.enumerate().map(((i, r)) => (rotulo(str(desde + i)),) + r.enumerate().map(((x, t)) => celda(x + 1, i + 2, t))).flatten(),
    ))
}
