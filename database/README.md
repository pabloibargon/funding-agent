# Catálogo de ejemplo

El catálogo que se abre con Funding Agent recoge 494 fichas del 14 de diciembre de 2026. Cada ficha conserva el enlace a su publicación original, donde se puede comprobar si la convocatoria sigue abierta.

| Fuente | Fichas |
| --- | ---: |
| BDNS | 304 |
| UKRI | 122 |
| Funding & Tenders | 50 |
| Wellcome | 6 |
| ACCIÓ | 6 |
| SPRI | 6 |

Además de los resúmenes, la copia incluye 9.946 secciones, 266 documentos, 24.649 fragmentos de texto y los metadatos de las convocatorias. Contiene los esquemas de Crawlstr y Funding Agent. Los perfiles de solicitantes, las conversaciones y los modelos quedan fuera de la copia.

De las 129 preguntas del cuestionario, cinco son generales. El cuestionario se basa en 387 condiciones.

## Abrir el catálogo con Docker

Desde la raíz del repositorio, `docker compose up --build` comprueba la integridad de la copia y la restaura al crear la base de datos. En los siguientes arranques se conservan los datos existentes. Se puede [probar la aplicación](../README.md) en el puerto 8501 o abrir una instancia independiente con las tablas vacías en el puerto 8502.

```sh
LOAD_SAMPLE=0 APP_PORT=8502 docker compose -p funding-vacio up --build
```

## Restaurar la copia en PostgreSQL

Los archivos `grants.dump.00`, `.01` y `.02` forman un único volcado de PostgreSQL 17 comprimido con Zstandard. Para consultarlo por separado se necesitan las herramientas de PostgreSQL 17, pgvector y permisos para crear una base de datos y habilitar la extensión.

Desde `database/`, estos comandos verifican las tres partes y restauran el catálogo en una base nueva llamada `grants_demo`.

```sh
sha256sum -c SHA256SUMS &&
  createdb grants_demo &&
  cat grants.dump.?? | pg_restore --no-owner --no-acl --exit-on-error --single-transaction -d grants_demo &&
  psql -d grants_demo -c 'ANALYZE'
```

## Relación con la evaluación

Los identificadores y resúmenes coinciden con los del [catálogo de la evaluación](../evaluation/analysis/benchmarks/regional/catalogue.jsonl).
