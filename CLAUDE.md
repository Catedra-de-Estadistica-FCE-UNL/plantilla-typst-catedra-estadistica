# plantilla-typst-catedra-estadistica

Paquete Typst `plantilla-typst-catedra-estadistica` de la Cátedra de Estadística (FCE-UNL). La raíz del repo es el paquete.

- Cómo usar el paquete para escribir documentos: `GUIA.md` (leerla antes de crear o editar documentos).
- Los documentos de la cátedra están en el repo `Catedra-de-Estadistica-FCE-UNL/catedra-estadistica`
  (local: `../catedra-estadistica/typst/`) e importan `@local/plantilla-typst-catedra-estadistica:<versión>`.
- En local, `%APPDATA%\typst\packages\local\plantilla-typst-catedra-estadistica\<versión>` es un enlace a esta carpeta, así que los cambios
  se ven al compilar sin copiar nada.
- Para trabajar con IA (cualquier asistente): darle siempre el repositorio de los materiales,
  <https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica>, y en última instancia la organización,
  <https://github.com/orgs/Catedra-de-Estadistica-FCE-UNL/repositories>. De este paquete, lo que hay que leer es `GUIA.md` y este archivo.
- En typst.app se publica como paquete privado desde el proyecto vinculado a este repo.

## Al modificar el paquete

El paquete lo mantiene Jonatan Perren. Solo se modifica cuando él lo pide explícitamente; si otra persona necesita algo
que el paquete no tiene, se le indica que se lo informe a Jonatan (ver "Reglas para Claude" en `GUIA.md`).

1. Mantener los colores por rol (nunca literales en componentes) y documentar en `GUIA.md` cada componente o parámetro nuevo.
2. Compilar `ejemplos/*.typ` (`typst compile --root . ejemplos/tp.typ`) y, si el cambio afecta documentos,
   compilar los de `catedra-estadistica/typst/`.
3. Cambios incompatibles o visibles: subir la versión en `typst.toml`, anotar en `CHANGELOG.md`, crear tag `vX.Y.Z`
   y actualizar el enlace local y los imports de los documentos.
