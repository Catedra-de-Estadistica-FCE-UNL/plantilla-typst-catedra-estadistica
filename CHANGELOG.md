# Cambios

Cada versión publicada en typst.app lleva un tag `vX.Y.Z` en este repo.
Al cambiar la versión hay que actualizar el import de los documentos (`@local/catedra:X.Y.Z`).

## 0.1.0 — 2026-11-30

Primera versión.

- Plantillas: `cuaderno`, `tp`, `consigna`, `examen`, `documento` (sobria, institucional, banda, número) y `banner`.
- Paletas por asignatura (EA azul-coral, EI verde-naranja, IE FCE, cátedra pizarra) con roles semánticos.
- Componentes de contenido, actividades con incisos `+` y soluciones condicionales (semántica del paquete de parciales).
- Gráficos a partir de datos: barras, bastones, histograma, líneas, dispersión, caja, torta, Lorenz, bidireccional, normal.
- Hoja de ruta y tiempos automáticos en los cuadernos.
