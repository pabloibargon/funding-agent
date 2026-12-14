# Catálogo de ejemplo

La copia del 14 de diciembre de 2026 contiene 494 fichas, 9.946 secciones, 266 documentos y 24.649 fragmentos de texto. Incluye los metadatos extraídos y el cuestionario de 129 preguntas, cinco de ellas generales. Los textos proceden de los portales públicos indicados en cada registro y conservan sus enlaces de origen. Se trata de una captura histórica y algunas convocatorias pueden haber cerrado. Comprueba los plazos y las condiciones en la publicación oficial.

| Fuente | Fichas |
| --- | ---: |
| BDNS | 304 |
| UKRI | 122 |
| Funding & Tenders | 50 |
| Wellcome | 6 |
| ACCIÓ | 6 |
| SPRI | 6 |

Los identificadores y resúmenes corresponden al [catálogo utilizado en la evaluación](../evaluation/analysis/benchmarks/regional/catalogue.jsonl). Para distribuir la copia se recalcularon con EmbeddingGemma los vectores antiguos de la BDNS, con 768 dimensiones. En 50 fragmentos de un PDF se recuperó la codificación de las letras y los espacios que la fuente del documento había desplazado al área de uso privado de Unicode. Se mantienen las predicciones y mediciones originales de los bancos de evaluación.

El cuestionario se generó sobre 387 condiciones. Las 26 condiciones incorporadas después siguen disponibles para evaluar el perfil, aunque carecen de preguntas asociadas en esta copia. Para generar otro cuestionario con el catálogo actual, ejecuta `docker compose run --rm --build questionnaire` desde la raíz. Esta operación utiliza Qwen y puede tardar en CPU.

## Carga con Docker

`docker compose up --build` inicia la aplicación y restaura la copia al crear la base de datos. Para empezar con las tablas vacías utiliza `LOAD_SAMPLE=0` en la primera ejecución. El servicio `db-init` comprueba la integridad de las partes antes de restaurar en una sola transacción. Los reinicios conservan la base ya inicializada. Para ensayar otra configuración sin perder los datos, utiliza otro nombre de proyecto Compose y otro puerto.

```sh
LOAD_SAMPLE=0 APP_PORT=8502 docker compose -p funding-vacio up --build
```

## Verificación y restauración manual

Los archivos `grants.dump.00`, `.01` y `.02` son partes consecutivas de un solo volcado en formato personalizado de PostgreSQL 17 con compresión Zstandard. Desde este directorio, con las herramientas de PostgreSQL 17 y pgvector disponibles, el siguiente ejemplo crea una base nueva. El usuario debe poder crear la base y habilitar la extensión.

```sh
sha256sum -c SHA256SUMS &&
  createdb grants_demo &&
  cat grants.dump.?? | pg_restore --no-owner --no-acl --exit-on-error --single-transaction -d grants_demo &&
  psql -d grants_demo -c 'ANALYZE'
```

La copia incluye los esquemas de Crawlstr y Funding Agent, sin perfiles de solicitantes, sesiones de chat ni modelos. Los modelos se descargan por separado al ejecutar los servicios.
