# plantilla-typst-catedra-estadistica

Paquete Typst de la Cátedra de Estadística · FCE-UNL.

```typ
#import "@local/plantilla-typst-catedra-estadistica:0.1.0": *
#show: tp.with(asignatura: "ea", numero: 2, unidad: 2, titulo: [Regresión y asociación])
```

Documentación de uso: [GUIA.md](GUIA.md). Cambios: [CHANGELOG.md](CHANGELOG.md).

## Organización

Este repositorio es parte de la organización [Cátedra de Estadística · FCE-UNL](https://github.com/Catedra-de-Estadistica-FCE-UNL).
Los proyectos no son independientes: todos dependen en alguna medida de los otros, ya sea en
el estilo o en la información. Se trabajan clonados uno al lado del otro en la misma carpeta
(`GitHub/`).

| Repositorio | Qué es | Qué necesita de los otros |
|---|---|---|
| **[plantilla-typst-catedra-estadistica](https://github.com/Catedra-de-Estadistica-FCE-UNL/plantilla-typst-catedra-estadistica)** (este) | Paquete Typst: asignaturas, paletas de colores y componentes. | Nada: es la referencia de todos. Define qué nombre, qué paleta y qué colores corresponden a cada materia. |
| [catedra-estadistica-manual-de-estilo](https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica-manual-de-estilo) | Paleta de colores de cada materia e íconos de los bots, para consultar. | Los colores de la plantilla y los íconos del bot. |
| [catedra-estadistica](https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica) | Materiales de las materias en Typst. Compila los PDF y los sube al Drive. | La plantilla, para escribir y dar estilo a cada documento. |
| [catedra-estadistica-banners](https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica-banners) | Banners HTML del aula virtual. | Los links del Drive a los PDF que genera `catedra-estadistica` (se buscan después de que los PDF estén subidos) y las paletas de la plantilla. |
| [catedra-estadistica-bot-telegram](https://github.com/Catedra-de-Estadistica-FCE-UNL/catedra-estadistica-bot-telegram) | Bots de Telegram (uno por materia y uno para profes). | Los archivos que hay en el Drive para compartir, los cronogramas (Google Sheets) y las paletas de la plantilla. |

El orden es: plantilla → `catedra-estadistica` (PDF en el Drive) → banners y bot (links y archivos).
Si cambia algo en uno (una paleta, un PDF nuevo, una carpeta del Drive, un cronograma), hay que
revisar los que dependen de él.
