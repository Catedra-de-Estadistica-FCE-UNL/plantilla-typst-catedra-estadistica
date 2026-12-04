#import "asignaturas.typ": resolver-asignatura

// Configuración del documento activo. La escribe la plantilla (cuaderno, tp, examen...)
// y la leen los componentes dentro de `context`.
#let cfg = state("catedra-cfg", (
  asignatura: resolver-asignatura("catedra"),
  tipo: "documento",
  estilo: "banda",          // "banda" | "sobria" | "institucional"
  resolucion: false,
  resoluciones: "verde",    // estilo de las resoluciones de TP: "verde" | "mostaza"
  comentarios: false,
))

// Paleta activa (usar dentro de `context`).
#let tema() = cfg.get().asignatura.paleta

#let fuentes = ("Source Sans Pro",)  // nombre con el que la trae typst.app (Source Sans 3 es la misma fuente renombrada)

#let meses = ("enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
  "agosto", "septiembre", "octubre", "noviembre", "diciembre")
#let ordinales = ("Primer", "Segundo", "Tercer", "Cuarto", "Quinto", "Sexto", "Séptimo")

// "Versión noviembre 2026". auto = mes y año de compilación; none = no se muestra.
#let texto-version(val) = if val == none { none } else if val == auto {
  let hoy = datetime.today()
  [Versión #meses.at(hoy.month() - 1) #hoy.year()]
} else [Versión #val]

// Formatea un número en castellano: coma decimal y punto de miles (desde 5 cifras).
//   num(1234.5) -> "1234,5"   num(201121) -> "201.121"   num(0.5, dec: 2) -> "0,50"
#let num(val, dec: none, miles: ".", desde: 5) = {
  if type(val) == content { return val }
  if type(val) == str { val = float(val) }
  let x = if dec != none { calc.round(float(val), digits: dec) } else { val }
  let neg = x < 0
  let a = calc.abs(x)
  let s = if type(a) == int { str(a) } else if dec == 0 { str(int(calc.round(a))) } else {
    let t = str(a)
    if calc.fract(a) == 0 and not t.contains(".") { t + ".0" } else { t }
  }
  let partes = s.split(".")
  let ent = partes.at(0)
  let fr = if partes.len() > 1 { partes.at(1) } else { "" }
  if dec != none and dec > 0 { fr = fr + "0" * calc.max(0, dec - fr.len()) }
  if dec == none and fr == "0" { fr = "" }
  if miles != none and ent.len() >= desde {
    let g = ()
    while ent.len() > 3 { g.insert(0, ent.slice(-3)); ent = ent.slice(0, -3) }
    g.insert(0, ent)
    ent = g.join(miles)
  }
  (if neg { "−" } else { "" }) + ent + (if fr != "" { "," + fr } else { "" })
}

// Porcentaje: pct(12.5) -> "12,5 %"
#let pct(val, dec: none) = num(val, dec: dec) + " %"
