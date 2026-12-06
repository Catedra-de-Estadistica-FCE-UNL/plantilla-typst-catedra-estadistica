// Manual (documento sobrio de cátedra) con conversaciones de Telegram y una planilla de prueba.
#import "../lib.typ": *
#show: documento.with(
  asignatura: ("catedra", (paleta: "pizarra-coral")),
  titulo: [Manual del bot de profes],
  subtitulo: [Suspensiones y cronograma],
  sup: [Cátedra de Estadística · Guía para docentes],
)

= Suspender una clase

Con `/suspender` se elige el día y qué pasa con la clase: en la columna Estado queda #opcion[Suspendida, se corre].

#columnas(alinear: top,
  chat(titulo: [Bot de profes],
    vos[/suspender],
    bot([¿En qué materia querés suspender una clase?], botones: ([Estadística para Administradores], [Estadística 1])),
    toque[Estadística para Administradores],
    bot([¿Qué día no hay clase en *Estadística para Administradores — Comisión 1*?],
      botones: (([Hoy (lun 15/3)], [Mañana (mar 16/3)]), [Otro día (lo escribo)])),
    aclaracion[Se puede cancelar en cualquier paso con /cancelar.],
  ),
  [La conversación sigue hasta confirmar. Nada se escribe en la planilla ni se avisa antes.],
)

#planilla(([Fecha], [Semana], [Estado], [N° de clase], [Tema]),
  ([lun 15/03/2027], [1], [Clase], [1], [Introducción]),
  ([mié 17/03/2027], [1], [Suspendida, se corre], [], []),
  ([lun 22/03/2027], [2], [Clase], [2], [Tablas]),
  grises: (1, 3, 4), marcar: (1,))

= Variantes

#planilla(([Fecha], [Estado], [N° de clase], [Horario]),
  ([06/04/2027], [Suspendida, se recupera], [6], []),
  ([10/04/2027], [Recuperación], [6], [10:00 a 12:00]),
  letras: ("A", "D", "E", "M"), desde: 8, grises: (2,), marcar: ((0, "acento"), (1, "ok")))

#chat(titulo: none, partir: true,
  bot([Lista:

    *1.* primera \
    *2.* segunda], botones: ([1\. Primera], [2\. Segunda])),
  vos[Un texto largo que escribe quien usa el bot y ocupa más de una línea para ver cómo se corta el globo a la derecha.],
)
