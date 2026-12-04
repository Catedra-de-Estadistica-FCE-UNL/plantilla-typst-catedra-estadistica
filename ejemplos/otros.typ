// Protocolo (documento sobrio de cátedra) de prueba.
#import "../lib.typ": *
#show: documento.with(
  titulo: [Protocolo de edición del aula virtual],
  subtitulo: [Para todas las asignaturas de la cátedra],
  sup: [Cátedra de Estadística · FCE-UNL],
)

Este protocolo vale para todas las asignaturas de la cátedra.

= Cuestiones organizativas

== Dónde se guardan las versiones de trabajo #etiqueta[Todo el equipo]

#tabla(([Tipo de material], [Dónde está la versión de trabajo]), columnas: (4.6cm, 1fr), alinear: left, ancho: 100%,
  ([Documentos de texto], [En los proyectos de Typst de la cátedra.]),
  ([Guion de clases], [En PowerPoint, en la sección de cada unidad.]))

= Al agregar o modificar un archivo

+ Actualizar la versión de trabajo.
+ Subir el archivo debajo de la sección como disponible pero no visible.

#tener(titulo: [Antes de terminar, controlar que], color: "primario")[el archivo figure como «Disponible pero no visible».]

