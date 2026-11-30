#import "../lib.typ": *
#show: consigna.with(asignatura: "ea", numero: 1, titulo: [Un tablero estadístico para decidir el 2027],
  ficha: (([Modalidad], [Grupal, 5 integrantes]), ([Unidades], [1, 2 y 3]), ([Producto], [Tablero + video]), ([Entrega], [Tarea del aula virtual])))

= La situación

Ustedes son un equipo de cinco administradores que acaba de incorporarse a una organización. La dirección les pide *un tablero estadístico que le permita mirar los datos, entenderlos y decidir*.

#tabla(([Base], [Organización]), ([*A*], [Hospital]), ([*B*], [Club de fútbol]), ([*C*], [_[A completar por la cátedra]_]))

= Qué tienen que hacer

== Etapa 1 · Entender los datos y formular las preguntas #h(1fr) #semaforo("ambar")

+ Lean la ficha de la organización y describan la base.
+ Formulen entre *tres y cinco preguntas* que la dirección necesita responder.

== Etapa 5 · El tablero #h(1fr) #semaforo("verde")

+ Diseñen un tablero de una sola pantalla.

#tener(titulo: [Semáforo de uso de la IA], color: "acento")[
  #semaforo("rojo") sin IA · #semaforo("ambar-claro") · #semaforo("ambar") · #semaforo("verde-claro") · #semaforo("verde") IA como copiloto.
]

= Cómo se evalúa

#tabla(([], [Criterio]), alinear: (center, left), ancho: 100%, columnas: (1cm, 1fr),
  (1, [Pertinencia de las preguntas en relación con la decisión de la organización.]),
  (2, [Corrección en la elección y el cálculo de indicadores, gráficos, regresión y series.]))
