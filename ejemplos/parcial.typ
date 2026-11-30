#import "../lib.typ": *
#show: examen.with(
  tipo: "parcial", asignatura: "ie", numero: 1, tema: 1,
  resolucion: true, comentarios: true,
  fecha: "24/09/2026", tribunal: "Perren, Santorrone, Tedesca", tiempo: "120 min",
  numeros: "punto",
)

#actividad(puntos: 25)[
  Una entidad bancaria registra los reclamos diarios de sus clientes por demoras en la acreditación de transferencias, según el canal de originación de la cuenta: cuentas abiertas por aplicación móvil ($X$) y cuentas abiertas en sucursal física ($Y$). La distribución conjunta de probabilidad $f(x, y)$ es:

  #tabla(($X backslash Y$, $0$, $1$, $2$, $3$),
    ($0$, $0.10$, $0.08$, $0.04$, $0.03$),
    ($1$, $0.12$, $0.15$, $0.10$, $0.08$),
    ($2$, $0.05$, $0.10$, $0.08$, $0.07$))

  + Sabiendo que el canal de aplicación móvil registró 2 reclamos en un día, determine la probabilidad de que el canal de sucursal física presente como máximo 1 reclamo ese mismo día.

    #solucion[
      Se desea $P(Y <= 1 | X = 2)$:
      $ P(X = 2, Y <= 1) = f(2, 0) + f(2, 1) = 0.05 + 0.10 = 0.15 $
      $ P(X = 2) = 0.05 + 0.10 + 0.08 + 0.07 = 0.30 $
      Luego $P(Y <= 1 | X = 2) = 0.15 / 0.30 = 0.50$.
    ]

  + Interprete el resultado obtenido en el inciso a desde una perspectiva frecuentista. #comentario("Jonatan")[¿Pedimos también la interpretación subjetiva?]

    #solucion[En aproximadamente el #pct(50) de los días en los que el canal móvil registre 2 reclamos, la sucursal presentará como máximo 1 reclamo.]

  + Si cada reclamo vía aplicación cuesta #precio(8000) y cada reclamo vía sucursal #precio(15000), calcule el costo promedio total diario.

    #solucion[
      $ esp(C) = 8000 dot esp(X) + 15000 dot esp(Y) = 8000 dot 1.05 + 15000 dot 1.31 = 28050 $
      #conclusion[El banco debe prever un costo promedio de #precio(28050) por día.]
    ]
]

#actividad(puntos: 20)[
  Sea $W$ el tiempo, en meses, hasta la primera falla técnica, con $W tilde.op dExp(beta = 1/3)$. Demuestre, con la función generadora de momentos, que $esp(W) = 1/3$.

  #solucion[
    $ M_W (t) = 3/(3 - t), quad t < 3 quad ==> quad M'_W (0) = 3/3^2 = 1/3 $
    #conclusion[Queda demostrado que $esp(W) = 1/3$ meses.]
  ]
]
