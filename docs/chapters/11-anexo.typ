#heading(numbering: none)[Anexo A. Reproducción de los análisis] <anexo>

#heading(level: 2, numbering: none)[Código y materiales de referencia]

El repositorio público de #link("https://github.com/pabloibargon/funding-agent")[Funding Agent] incluye #link("https://github.com/pabloibargon/crawlstr")[Crawlstr] como submódulo. Ambos proyectos toman la #link("https://peps.python.org/pep-0257/")[PEP 257] como referencia para las cadenas de documentación (_docstrings_) y usan anotaciones de tipo para los parámetros y valores de retorno.

```sh
git clone --recurse-submodules https://github.com/pabloibargon/funding-agent.git
cd funding-agent
```

#figure(table(
  columns: (0.8fr, 1.4fr),
  inset: (x: 4pt, y: 3pt),
  table.header([Material], [Localización]),
  [Ejemplos bilingües], [`evaluation/crawlstr/benchmark/data/`],
  [Resultados por caso], [`evaluation/analysis/benchmarks/`],
  [Catálogo y cuestionario], [`database/`],
  [Ingesta y auditoría regional], [`evaluation/analysis/regional/`],
  [Comparación léxica], [`evaluation/analysis/lexical.py`],
  [Objetivos y reproducción], [`evaluation/analysis/objectives/README.md`],
  [Comparación por fuente], [`evaluation/analysis/benchmarks/panel/`],
  [Casos de la aplicación], [`evaluation/funding-agent/benchmark/data/`],
), caption: [Archivos necesarios para revisar las comparaciones de la memoria.])

La ejecución del 14 de diciembre de 2026 utilizó los modelos locales `d1:2b` (`11485dc8a229`), `crawlstr-d1:16k` (`51ae585bdfe4`), `embeddinggemma` (`85462619ee72`) y `lfm3` (`b36a103fe2f8`). Se indican los primeros 12 caracteres de cada huella. El modelo de entidades corresponde al punto de control `fastino/gliner2.5-multi-v1`, revisión `7b005274e82d`.

#heading(level: 2, numbering: none)[Recalcular resultados guardados]

```sh
b=evaluation/analysis/benchmarks
python3 evaluation/analysis/check_benchmarks.py
python3 "$b/panel/report.py"
python3 evaluation/analysis/regional/check.py
python3 evaluation/analysis/lexical.py "$b/crawlstr/predictions.jsonl"
python3 evaluation/analysis/evidence.py "$b/crawlstr/predictions.jsonl"
python3 evaluation/analysis/diagnostics.py
(cd crawlstr && PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.report \
    ../evaluation/analysis/benchmarks/crawlstr/predictions.jsonl)
(cd funding-agent && PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.report \
    ../evaluation/analysis/benchmarks/funding-agent/predictions.jsonl)
```

#pagebreak(weak: true)
La comparación se basa en la traza de validación ampliada del 12 de diciembre de 2026, iniciada a las 12:12:47 UTC. Para reconstruir las entradas se agruparon los eventos `candidate` por estrategia, mientras que para las salidas se tomaron los eventos `production_final` en modo `compression` y para las decisiones se consultó `arm_summary`. El repositorio conserva los resultados agregados, aunque las trazas originales quedan fuera de los bancos de evaluación.

#heading(level: 2, numbering: none)[Pruebas y nueva inferencia]

Los bancos utilizan los datos congelados y los modelos locales, a los que se añade Chromium para las pruebas funcionales de navegación. Si la memoria es limitada, conviene ejecutar las tareas por separado mediante `--tasks` y guardar cada salida en un directorio diferente.

```sh
(cd crawlstr && uv run --locked poe check)
(cd funding-agent && uv run --locked poe check)
(cd crawlstr && PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --output /tmp/crawl)
(cd funding-agent && PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run --output /tmp/funding)
```

Al ejecutar las pruebas con las entradas de cada módulo de `panel/`, seleccionadas mediante `--data`, los casos omitidos indican qué dependencias locales faltan. Para reconstruir la comparación multilingüe sin repetir la inferencia se utiliza `python3 evaluation/analysis/regional/evaluate.py`, cuyo directorio contiene también las direcciones, consultas y órdenes de ingesta.

#heading(level: 2, numbering: none)[Ejecución del prototipo]

Con el submódulo Crawlstr inicializado, `docker compose up --build` inicia PostgreSQL con pgvector, restaura el catálogo en un volumen nuevo y descarga los modelos para consultar la aplicación en `http://localhost:8501`. La opción `LOAD_SAMPLE=0` permite crear una base vacía. Para ejecutar cada fase por separado fuera de Docker, se configuran los modelos en Ollama y la misma base de datos en ambos proyectos mediante `CRAWLSTR_POSTGRES_DSN`.

```sh
(cd crawlstr && uv run python -m crawlstr /ruta/a/config.yml)
(cd funding-agent && uv run python -m funding questionnaire)
(cd funding-agent && uv run python -m funding app)
```

Los tres comandos permiten, por este orden, guardar los registros y sus metadatos, generar y almacenar el cuestionario e iniciar la aplicación. Para compilar la memoria desde la raíz del proyecto se utiliza `typst compile docs/main.typ docs/main.pdf`.
