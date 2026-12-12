#import "config.typ": tema

// Semáforo de uso de inteligencia artificial (cinco niveles, común a toda la cátedra).
#let niveles-ia = (
  (clave: "rojo", nombre: "Rojo", color: rgb("#c83b38"),
    titulo: [Sin IA.], desc: [Todo se resuelve con conocimientos propios, sin herramientas de IA.]),
  (clave: "ambar-claro", nombre: "Ámbar claro", color: rgb("#f2c14e"),
    titulo: [Ideas y estructura.], desc: [La IA puede usarse para buscar ideas, enfoques o esquemas. El producto final es propio.]),
  (clave: "ambar", nombre: "Ámbar", color: rgb("#e0a21b"),
    titulo: [Edición y refinamiento.], desc: [La IA puede mejorar la claridad y la redacción de un trabajo propio, sin aportar contenido nuevo.]),
  (clave: "verde-claro", nombre: "Verde claro", color: rgb("#7cc48f"),
    titulo: [Tareas concretas.], desc: [La IA puede ejecutar tareas puntuales (calcular, graficar). El resultado se revisa críticamente; la interpretación y las conclusiones son propias.]),
  (clave: "verde", nombre: "Verde", color: rgb("#2e9e5b"),
    titulo: [IA como copiloto.], desc: [La IA puede integrarse en todo el proceso de trabajo, con revisión crítica y declaración de uso.]),
)

// Nivel por índice (0-4) o por clave ("rojo", "ambar-claro", "ambar", "verde-claro", "verde").
#let nivel-ia(n) = {
  if type(n) == int { return niveles-ia.at(n) }
  let k = lower(n).replace(" ", "-").replace("á", "a")
  let r = niveles-ia.filter(x => x.clave == k)
  assert(r.len() == 1, message: "nivel de IA desconocido: " + n)
  r.first()
}

// Cinco luces con la del nivel encendida; las apagadas, pálidas y al 40 % de opacidad.
#let luces(n, radio: 4pt) = {
  let i = niveles-ia.position(x => x.clave == nivel-ia(n).clave)
  box(baseline: radio / 2, stack(dir: ltr, spacing: radio * 0.6, ..niveles-ia.enumerate().map(((j, x)) =>
    if i == j { circle(radius: radio, stroke: 0.6pt + x.color, fill: x.color) }
    else { circle(radius: radio, stroke: 0.6pt + x.color.transparentize(60%), fill: x.color.lighten(80%).transparentize(60%)) })))
}

// Una luz con el nombre del nivel (para usar en línea o en títulos).
#let semaforo(n) = {
  let x = nivel-ia(n)
  [#box(baseline: 1pt, circle(radius: 4.5pt, fill: x.color))#h(3pt)#text(weight: "bold")[#x.nombre]]
}

// Franja "USO DE IA: ..." debajo del título de una actividad.
#let franja-ia(n) = {
  let x = nivel-ia(n)
  block(above: 0pt, fill: x.color.lighten(85%), stroke: (bottom: 0.6pt + x.color.lighten(40%)), width: 100%, inset: (x: 10pt, y: 6pt),
    grid(columns: (auto, 4.1cm, 1fr), column-gutter: 8pt, align: horizon,
      luces(n), text(fill: x.color.darken(25%), weight: "bold", size: 8.5pt)[USO DE IA: #upper(x.nombre)], text(size: 8.5pt)[*#x.titulo* #x.desc]))
}

// Tabla de referencia de los cinco niveles.
#let tabla-ia() = table(
  columns: (1.9cm, 2.1cm, 1fr), stroke: none, inset: (x: 4pt, y: 4pt), align: left + horizon,
  fill: (_, y) => if calc.even(y) { rgb("#f7f8fa") },
  ..niveles-ia.enumerate().map(((i, x)) => (
    luces(i), text(fill: x.color.darken(20%), weight: "bold", size: 9.5pt, x.nombre),
    text(size: 8.8pt)[*#x.titulo* #x.desc])).flatten())

// Párrafo estándar del semáforo para las consignas generales de un TP.
//   declaracion: auto = texto estándar; none = sin texto; o contenido propio
#let semaforo-ia(declaracion: auto) = [
  *Semáforo de uso de IA.* Cada actividad indica, debajo de su título, cuánto se puede usar la inteligencia artificial. La luz encendida marca el nivel:
  #pad(left: 0.4cm, tabla-ia())
  #if declaracion == auto [Si se usa IA, la entrega incluye una breve *declaración de uso*: qué herramienta, para qué se usó y qué se verificó en forma personal.] else { declaracion }
]

// Leyenda breve de la escala en una línea (consignas de AATD): de «Sin IA» a «IA como copiloto».
#let escala-ia() = [Sin IA #h(4pt) #luces(0, radio: 5pt) #h(4pt) … #h(4pt) #luces(4, radio: 5pt) #h(4pt) IA como copiloto.]

// Título de etapa (nivel 2) con las cinco luces de IA a la derecha: etapa([Entender los datos], ia: "ambar")
#let etapa(titulo, ia: none) = heading(level: 2, if ia == none { titulo } else [#titulo #h(1fr) #luces(ia, radio: 5pt)])
