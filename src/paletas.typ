// Paletas de color con roles semánticos.
// Ningún componente usa colores literales: todos piden un rol a la paleta activa.

// Crea una paleta completa a partir de unos pocos colores.
// Los roles que no se indican se derivan de `primario` y `acento`.
#let crear-paleta(
  primario: rgb("#1b5580"),
  acento: rgb("#de5552"),
  tinta: rgb("#22303d"),        // texto corriente
  secundario: rgb("#5d6d7e"),   // textos atenuados, fuentes, ejes
  recurso: rgb("#22897a"),      // recursos del aula virtual (videos, enlaces)
  lectura: rgb("#c8891e"),      // lecturas recomendadas
  ok: rgb("#2e7d4f"),           // resoluciones, "verdadero"
  primario-suave: auto,         // fondo de definiciones
  acento-suave: auto,           // fondo de ejemplos y contextos
  neutro-suave: auto,           // fondo de notas ("para tener en cuenta")
  recurso-suave: auto,
  lectura-suave: auto,
  ok-suave: auto,
  primario-claro: auto,         // texto claro sobre el primario (portadas)
  primario-medio: auto,         // segunda serie de gráficos, bordes
  primario-oscuro: auto,        // variante oscura del primario
  linea: rgb("#d5dde5"),        // filetes de tablas
  cebra: auto,                  // filas alternas de tablas
  grilla: rgb("#e1e8ef"),       // grilla de gráficos
) = {
  let d(val, x) = if val == auto { x } else { val }
  (
    primario: primario,
    acento: acento,
    tinta: tinta,
    secundario: secundario,
    recurso: recurso,
    lectura: lectura,
    ok: ok,
    primario-suave: d(primario-suave, primario.lighten(91%)),
    acento-suave: d(acento-suave, acento.lighten(90%)),
    neutro-suave: d(neutro-suave, rgb("#f2f4f6")),
    recurso-suave: d(recurso-suave, recurso.lighten(89%)),
    lectura-suave: d(lectura-suave, lectura.lighten(88%)),
    ok-suave: d(ok-suave, rgb("#f3f8f2")),
    primario-claro: d(primario-claro, primario.lighten(75%)),
    primario-medio: d(primario-medio, primario.lighten(45%)),
    primario-oscuro: d(primario-oscuro, primario.darken(25%)),
    linea: linea,
    cebra: d(cebra, primario.lighten(96%)),
    grilla: grilla,
  )
}

// Paletas registradas. Para agregar una: sumar una entrada con crear-paleta(...).
#let paletas = (
  // Estadística para Administradores (LA)
  azul-coral: crear-paleta(
    primario: rgb("#1b5580"), acento: rgb("#de5552"), tinta: rgb("#22303d"),
    primario-suave: rgb("#eaf1f7"), acento-suave: rgb("#fceeed"), neutro-suave: rgb("#f2f4f6"),
    recurso: rgb("#22897a"), recurso-suave: rgb("#e6f3f0"),
    lectura: rgb("#c8891e"), lectura-suave: rgb("#fcf3e2"),
    primario-claro: rgb("#c9d7e3"), primario-medio: rgb("#8daac0"), primario-oscuro: rgb("#143f61"),
    cebra: rgb("#f6f9fc"),
  ),
  // Estadística I (LE)
  verde-naranja: crear-paleta(
    primario: rgb("#2f4a3b"), acento: rgb("#e8894e"), tinta: rgb("#262a2e"),
    primario-suave: rgb("#e9efea"), acento-suave: rgb("#fbe3d3"), neutro-suave: rgb("#f3f3f1"),
    recurso: rgb("#5a7d66"), recurso-suave: rgb("#eef3ef"),
    lectura: rgb("#b9773a"), lectura-suave: rgb("#f8eee2"),
    primario-claro: rgb("#cfdad2"), primario-medio: rgb("#8fa89a"), primario-oscuro: rgb("#22362b"),
    linea: rgb("#d3d9d4"), cebra: rgb("#f7f9f7"), grilla: rgb("#e1e7e2"),
  ),
  // Documentos de la cátedra (protocolos, acuerdos)
  pizarra: crear-paleta(
    primario: rgb("#2f3e4e"), acento: rgb("#8a9bab"), tinta: rgb("#1f2933"),
    secundario: rgb("#8a9bab"), neutro-suave: rgb("#f3f5f7"), primario-suave: rgb("#f3f5f7"),
    linea: rgb("#d5dbe1"),
  ),
  // Pizarra con acento coral: presentaciones de la cátedra (el acento se ve sobre capturas grises)
  pizarra-coral: crear-paleta(
    primario: rgb("#34495e"), acento: rgb("#de5552"), tinta: rgb("#1f2933"),
    secundario: rgb("#6b7b8c"), neutro-suave: rgb("#f3f5f7"),
  ),
  // Colores institucionales FCE (azul) y FHUC (naranja): sobria
  fce: crear-paleta(
    primario: rgb("#001489"), acento: rgb("#ea7600"), tinta: rgb("#1f2933"),
  ),
)

// Devuelve una paleta: por nombre registrado, o la misma si ya es un diccionario.
#let paleta(p) = if type(p) == str {
  assert(p in paletas, message: "paleta desconocida: " + p + ". Disponibles: " + paletas.keys().join(", "))
  paletas.at(p)
} else { p }

// Colores para series de gráficos, en orden de uso.
#let series(p) = (p.primario, p.acento, p.lectura, p.recurso, p.primario-medio, p.secundario)
