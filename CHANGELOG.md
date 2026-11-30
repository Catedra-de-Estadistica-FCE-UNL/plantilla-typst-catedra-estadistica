# Cambios

Cada versión publicada en typst.app lleva un tag `vX.Y.Z` en este repo.
Al cambiar la versión hay que actualizar el import de los documentos (`@local/plantilla-typst-catedra-estadistica:X.Y.Z`).

## Sin publicar

- Fuente: `Source Sans Pro` (la que trae typst.app) en lugar de `Source Sans 3`. Se republica como 0.1.0.
- `tp` y `examen`: `--input resolucion=true|false` al compilar fuerza la versión con o sin soluciones.

## 0.1.0 — 2026-11-30

Primera versión. El paquete se llama `plantilla-typst-catedra-estadistica` (antes `catedra`).

- Plantillas: `cuaderno`, `tp`, `consigna`, `examen`, `documento` (sobria, institucional, banda, número) y `banner`.
- Paletas por asignatura (EA azul-coral, EI verde-naranja, IE FCE, cátedra pizarra) con roles semánticos.
- Componentes de contenido, actividades con incisos `+` y soluciones condicionales (semántica del paquete de parciales).
- Gráficos a partir de datos: barras, bastones, histograma, líneas, dispersión, caja, torta, Lorenz, bidireccional, normal.
- Hoja de ruta y tiempos automáticos en los cuadernos.
