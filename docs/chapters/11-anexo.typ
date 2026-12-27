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

La ejecución del 14 de diciembre de 2026 utilizó los modelos locales `d1:2b` (`11485dc8a229`), `crawlstr-d1:16k` (`51ae585bdfe4`), `embeddinggemma` (`85462619ee72`) y `lfm3` (`b36a103fe2f8`). Se indican los primeros doce caracteres de cada huella. El modelo de entidades corresponde al punto de control `fastino/gliner2.5-multi-v1`, revisión `7b005274e82d`.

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
La comparación de entradas y salidas utiliza la traza de validación ampliada del 12 de diciembre de 2026, iniciada a las 12:12:47 UTC. Se toman los eventos `candidate` por pertenencia a cada estrategia y los eventos `production_final` en modo `compression`. Las decisiones proceden de `arm_summary`. El repositorio conserva los resultados agregados de esta comparación histórica. Las trazas originales no se distribuyen con los bancos de evaluación.

#heading(level: 2, numbering: none)[Pruebas y nueva inferencia]

Los bancos utilizan los datos congelados y los modelos locales. Para evitar competencia por la memoria se pueden ejecutar las tareas por separado mediante `--tasks` y guardar cada salida en un directorio diferente. Las pruebas funcionales de navegación requieren además Chromium.

```sh
(cd crawlstr && uv run --locked poe check)
(cd funding-agent && uv run --locked poe check)
(cd crawlstr && PYTHONPATH=../evaluation/crawlstr uv run python -m benchmark.run --output /tmp/crawl)
(cd funding-agent && PYTHONPATH=../evaluation/funding-agent uv run python -m benchmark.run --output /tmp/funding)
```

El argumento `--data` permite seleccionar las entradas de cada módulo en `panel/`. Las pruebas con servicios locales indican qué dependencias faltan cuando se omite un caso. La comparación multilingüe se reconstruye sin inferencia mediante `python3 evaluation/analysis/regional/evaluate.py`. Las direcciones, consultas y órdenes de ingesta se recogen en el mismo directorio.

#heading(level: 2, numbering: none)[Ejecución del prototipo]

Con el submódulo Crawlstr inicializado, `docker compose up --build` inicia PostgreSQL con pgvector, restaura el catálogo en un volumen nuevo y descarga los modelos para consultar la aplicación en `http://localhost:8501`. La opción `LOAD_SAMPLE=0` permite crear una base vacía. Para ejecutar cada fase por separado fuera de Docker, se configuran los modelos en Ollama y la misma base de datos en ambos proyectos mediante `CRAWLSTR_POSTGRES_DSN`.

```sh
(cd crawlstr && uv run python -m crawlstr /ruta/a/config.yml)
(cd funding-agent && uv run python -m funding questionnaire)
(cd funding-agent && uv run python -m funding app)
```

La primera operación escribe registros y metadatos. La segunda genera y guarda el cuestionario. La tercera inicia la aplicación. La memoria puede compilarse desde la raíz con `typst compile docs/main.typ docs/main.pdf`.
