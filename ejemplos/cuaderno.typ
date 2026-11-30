#import "../lib.typ": *
#show: cuaderno.with(asignatura: "ei", unidad: 1, titulo: [Estadística descriptiva: mirar los datos para decidir])

Las organizaciones generan datos todo el tiempo: ventas, turnos, legajos, encuestas, pagos digitales. En esta unidad van a aprender a ordenarlos, resumirlos y mostrarlos para convertirlos en información útil.

#resultados(
  [Reconocer preguntas de gestión que puedan responderse mediante la descripción de datos.],
  [Definir variables estadísticas e identificar sus escalas de medición.],
  [Presentar datos mediante tablas y gráficos adecuados.],
)

#hoja-de-ruta()
#pagebreak()

#sec(none, [Video introductorio y sobre los ejemplos], min: 10, video: 5, oculta: true)
#video([Mirar para decidir], "https://youtu.be/uHEkJwdsBMM", dur: 5)[Un video para empezar: qué preguntas de la administración se responden con estadística descriptiva.]

#tener(titulo: [SOBRE LOS EJEMPLOS])[Los ejemplos de este cuaderno se construyeron con fines didácticos. Salvo que la fuente indique un organismo oficial, los datos son ficticios.]

#sec("1.1", [¿Qué es la estadística y para qué sirve en la gestión?], min: 5)

#pregunta("En la gestión")[Una tienda online registra miles de pedidos por mes. ¿Qué tendría que mirar quien administra para decidir mejor?]

#defi("Estadística")[Es una disciplina científica que se ocupa de la obtención, orden y análisis de un conjunto de datos variables, con el fin de obtener explicaciones y predicciones sobre fenómenos observados bajo situaciones de incertidumbre.]

#formula("Media aritmética", $overline(X) = (sum_(i=1)^n x_i) / n$)
#formula("Coeficiente de variación", $CV = S / overline(X) dot 100$)

#ejemplo("Satisfacción de asociados")[
  Una cooperativa encuestó a sus asociados de dos sucursales.
  #figura([Asociados según nivel de satisfacción con el servicio, por sucursal. Diciembre de 2025],
    barras(("Muy insatisfecho", "Insatisfecho", "Satisfecho", "Muy satisfecho"), (5, 15, 50, 30), (12, 24, 44, 20),
      leyenda: ([Sucursal Centro (80)], [Sucursal Norte (50)]), ylab: [% de asociados], xlab: [Nivel de satisfacción], dec: 1),
    fuente: [Cooperativa (datos ficticios).])
  #lectura[La sucursal Centro concentra más asociados satisfechos.]
]

#sec("1.2", [Gráficos para variables numéricas], min: 20, video: 4)

#subsec[Tabla de frecuencias]
#tabla(([Integrantes], [Hogares], [%]), (1, 3, 6), (2, 8, 16), (3, 12, 24), (4, 15, 30), (5, 12, 24), ([Total], 50, 100),
  titulo: [Hogares según cantidad de integrantes. Barrio Centro, 2025], fuente: [Relevamiento municipal (datos ficticios).], total: true)

#grid(columns: 2, gutter: 8pt,
  figura([Bastones], bastones((1, 2, 3, 4, 5, 6, 7), (3, 8, 12, 15, 8, 3, 1), xlab: [Integrantes], ylab: [Hogares], ancho: 6cm, alto: 3cm)),
  figura([Histograma], histograma((30, 36, 42, 48, 54, 60), (6, 11, 18, 24, 22), xlab: [Edad], ylab: [Asociados], ancho: 6cm, alto: 3cm)),
)

#figura([Duración de las llamadas al centro de atención],
  caja-bigotes(2, 5, 7, 11, 15, atipicos: (24,), extremos: (38,), xlab: [Duración (en minutos)]))

#grid(columns: 2, gutter: 8pt, align: horizon,
  figura([Curva de Lorenz], lorenz((0, .2, .4, .6, .8, 1), (0, .05, .15, .30, .52, 1), lado: 4.5cm)),
  figura([Medios de pago], torta((("Efectivo", 45), ("Débito", 30), ("Crédito", 15), ("Billetera", 10)))),
)

#figura([Ventas anuales y tendencia],
  lineas(range(2015, 2026).map(str), (4343, 4186, 4559, 4655, 4828, 5010, 5049, 5339, 5459, 5918, 5866),
    range(11).map(i => 4250 + 150 * i), leyenda: ([Ventas], [Tendencia]), ylab: [Unidades], cada: 2, sombra: (5, 6)),
  fuente: [Empresa (datos ficticios).])

#figura([Variación de ingresos por plan], bidireccional(("Básico", "Intermedio", "Superior", "Total"), (7.7, -3.0, -22.3, -3.7), xlab: [Variación a precios constantes (%)]))

#grid(columns: 4, gutter: 6pt, kpi([VENTAS], [\$ 12,3 M], detalle: [+4 % interanual]), kpi([CLIENTES], [1.204]), kpi([TICKET], [\$ 10.216]), kpi([NPS], [62]))

#leer([Berenson, M. y Levine, D. (2006). _Estadística para administración_.], [Capítulo 3], "https://example.org")[Profundiza las medidas descriptivas con ejemplos de gestión.]
