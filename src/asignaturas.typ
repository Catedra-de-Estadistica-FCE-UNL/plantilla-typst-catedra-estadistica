#import "paletas.typ": paleta

// Registro de asignaturas. La clave se pasa como `asignatura:` a cualquier plantilla.
//   nombre  : como aparece en encabezados y portadas
//   carrera : aparece en el pie ("Cátedra de Estadística · <carrera> · FCE-UNL"); none = se omite
//   banner  : rótulo superior de la portada del cuaderno (por defecto, el nombre)
//   lectura : rótulo del componente lectura[...]
//   paleta  : nombre de una paleta de paletas.typ (o un diccionario de crear-paleta)
#let asignaturas = (
  ea: (
    nombre: "Estadística para Administradores",
    carrera: "Licenciatura en Administración",
    lectura: [Lectura para decidir.],
    paleta: "azul-coral",
  ),
  ei: (
    nombre: "Estadística I",
    carrera: "Licenciatura en Economía",
    banner: "Estadística I · Licenciatura en Economía",
    lectura: [Lectura económica.],
    paleta: "verde-naranja",
  ),
  ie: (
    nombre: "Inferencia Estadística",
    carrera: none,
    paleta: "fce",
  ),
  catedra: (
    nombre: "Cátedra de Estadística",
    carrera: none,
    paleta: "pizarra",
  ),
)

// Normaliza `asignatura:`. Acepta:
//   - una clave registrada: "ea"
//   - un diccionario completo o parcial: (nombre: "...", paleta: "fce")
//   - una clave más ajustes: ("ea", (nombre: "Estadística"))
#let resolver-asignatura(a) = {
  let base = (nombre: "Cátedra de Estadística", carrera: none, banner: none, lectura: [Lectura.], paleta: "pizarra")
  let d = if type(a) == str {
    assert(a in asignaturas, message: "asignatura desconocida: " + a + ". Disponibles: " + asignaturas.keys().join(", "))
    asignaturas.at(a)
  } else if type(a) == array {
    asignaturas.at(a.at(0)) + a.at(1)
  } else { a }
  let r = base + d
  if r.banner == none { r.banner = r.nombre }
  r.paleta = paleta(r.paleta)
  r
}

// Paleta de una asignatura, para dibujos propios de un documento: #let p = colores("ea")
#let colores(a) = resolver-asignatura(a).paleta
