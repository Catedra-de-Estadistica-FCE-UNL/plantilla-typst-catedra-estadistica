#import "../lib.typ": *
#show: tp.with(asignatura: "ea", numero: 2, unidad: 2, titulo: [Regresión y asociación], resolucion: true)

#consignas[
  - Las actividades no se entregan y su realización es indispensable para complementar los aprendizajes logrados en los espacios de interacción pedagógica.
  - Es aconsejable tener un listado de las dudas que surgen al resolver para plantearlas en las clases.
  - En cada problema, definir la variable explicativa ($X$) y la explicada ($Y$) con sus unidades de medida. Las variables sin subíndice se escriben en mayúscula ($X$, $Y$, $hat(Y)$); con subíndice, en minúscula ($x_i$, $y_i$, $e_i$).
  - Todas las tablas y gráficos deben llevar *título* (qué, de quiénes, dónde y cuándo), *encabezados en contexto* y *fuente*. Los diagramas de dispersión llevan la leyenda de cada eje.
  - Cada resultado numérico debe ir acompañado de su *interpretación en el contexto* del problema.
  - Se usa *Excel* para los cálculos y gráficos, salvo que la actividad pida resolver con las sumas dadas.
  - #semaforo-ia()
]

#recurso([Regresión y asociación: relacionar variables para decidir], "https://aula-virtual/pegar-enlace-cuaderno-unidad-2", etiqueta: ([AULA VIRTUAL], [MATERIAL DE \ LA UNIDAD]))[Antes de empezar, repasar en el Cuaderno Interactivo de Estudio las secciones sobre la recta de mínimos cuadrados, el coeficiente de determinación, los gráficos de residuos y las medidas de asociación.]

#actividad(titulo: [Capacitación y ventas en una aseguradora], ra: (1, 2, 3, 4), ia: "rojo")[
  #contexto[Una compañía de seguros con sede en Santa Fe toma una prueba de capacitación a sus productores asesores antes de que empiecen a vender. La gerencia comercial quiere saber si la calificación de la prueba sirve para anticipar las ventas. Para eso, eligió al azar a 10 productores que ingresaron en 2025 y registró la calificación de la prueba (en puntos, de 0 a 5) y la cantidad de pólizas que vendió cada uno en su primer año de trabajo. Con esos datos obtuvo:

  #align(center, table(columns: 2, stroke: none, inset: (x: 10pt, y: 3pt), align: left,
    [Promedio de las calificaciones: 3,4 puntos], [$sum_(i=1)^n x_i^2 = 122,62$],
    [Promedio de pólizas vendidas: 137,1 pólizas], [$sum_(i=1)^n y_i^2 = 201.121$],
    [$n = 10$], [$sum_(i=1)^n x_i y_i = 4.954$]))
  #align(right, fuente[Gerencia comercial de la compañía (datos ficticios).])]

  + Definir la unidad experimental y las variables $X$ e $Y$, con sus unidades de medida.
  + Estimar, con las sumas dadas, la recta de regresión de mínimos cuadrados para estimar las pólizas vendidas a partir de la calificación.
  + Respondé: ¿en cuánto aumenta, en promedio, la cantidad estimada de pólizas vendidas por cada punto más en la calificación?
  + Interpretar la ordenada al origen y discutir si esa interpretación es válida.

  #solucion[
    #inc[a] Unidad experimental: cada productor asesor que ingresó en 2025 (muestra de 10). $X$: calificación de la prueba de capacitación (puntos); $Y$: cantidad de pólizas vendidas en el primer año (pólizas).

    #inc[b] $b = 292,6 \/ 7,02 approx 41,68$; $a = 137,1 - 41,68 dot 3,4 approx -4,62$. $hat(Y) = -4,62 + 41,68 X$.

    #inc[c] Se estima que, por cada punto más en la calificación, las ventas aumentan en promedio unas 41,7 pólizas.

    #inc[d] Con calificación 0 se venderían en promedio −4,6 pólizas: no tiene sentido. No se interpreta.
  ]
]

#actividad(titulo: [Agentes de tránsito y siniestros viales], ra: (2, 3, 4, 6), ia: "verde-claro")[
  #contexto[El Concejo Municipal de una ciudad santafesina evalúa aumentar la cantidad de agentes de tránsito para reducir los siniestros viales. Antes de decidir, pidió a la Secretaría de Movilidad que relevara, en ocho ciudades de tamaño similar, la cantidad promedio de agentes por turno y la cantidad de siniestros con personas lesionadas en septiembre de 2026.

  #tabla(([Ciudad], ..range(1, 9).map(str)),
    ([Agentes por turno], 15, 17, 25, 27, 17, 12, 11, 22),
    ([Siniestros], 17, 13, 5, 7, 7, 21, 19, 6),
    titulo: [Agentes de tránsito por turno y siniestros viales con lesionados en ocho ciudades santafesinas de tamaño similar. Septiembre de 2026],
    fuente: [Secretaría de Movilidad municipal (datos ficticios).])]

  + Construir el diagrama de dispersión. Respondé: ¿se observa una relación lineal? ¿De qué tipo?
  + Estimar con Excel la recta de regresión de mínimos cuadrados e interpretar la pendiente.
    #solucion[$hat(Y) = 29,39 - 0,96 X$. Por cada agente más por turno, los siniestros disminuyen en promedio 0,96 por mes.]

  #figura([Agentes por turno y siniestros viales. Ocho ciudades, septiembre de 2026],
    dispersion(((15, 17), (17, 13), (25, 5), (27, 7), (17, 7), (12, 21), (11, 19), (22, 6)), recta: (29.39, -0.96),
      xlab: [Agentes por turno], ylab: [Siniestros], xmin: 10, ymin: 0),
    fuente: [Secretaría de Movilidad municipal (datos ficticios).])
]
