# Búsqueda de convocatorias en catalán y euskera

El estudio analiza cómo Crawlstr recoge el contenido de seis fichas de ACCIÓ y seis de SPRI y cómo se localizan en un catálogo de 494 convocatorias.

Cada ficha tiene una consulta en catalán (`ca`), euskera (`eu`), castellano (`es`) e inglés (`en`).

## Consultas y datos

En el [informe regional](../benchmarks/regional/REPORT.md), cada fila de idioma repite los mismos seis objetivos de la fuente correspondiente. Un asistente de IA redactó las 48 consultas regionales antes del experimento. Las 48 consultas en castellano e inglés de la prueba de Crawlstr también se evaluaron sobre las 494 fichas.

Se pueden consultar y comprobar los resultados guardados desde la raíz del repositorio sin volver a visitar los portales.

```sh
python3 evaluation/analysis/regional/evaluate.py
python3 evaluation/analysis/regional/check.py
```

## Repetir el experimento

Para reproducir la búsqueda hacen falta los mismos identificadores y resúmenes del [catálogo de evaluación](../benchmarks/regional/catalogue.jsonl).

La ejecución requiere el entorno de Crawlstr, PostgreSQL, Ollama y los modelos en caché. Se selecciona la base de datos con `CRAWLSTR_POSTGRES_DSN`. **La fase de metadatos sustituye los de cada fuente y los dos últimos comandos sobrescriben los resultados guardados.**

```sh
export HF_HUB_OFFLINE=1 OMP_NUM_THREADS=3
for phase in ingest metadata; do
  for lang in eu ca; do
    crawlstr/.venv/bin/python evaluation/analysis/regional/ingest.py "$phase" "$lang"
  done
done
crawlstr/.venv/bin/python evaluation/analysis/regional/audit.py
crawlstr/.venv/bin/python evaluation/analysis/regional/evaluate.py --run
```

La primera fase omite las direcciones que ya existen, salvo que se indique `--refresh SLUG`. La segunda se detiene si el grupo de fichas de una fuente está incompleto o se ha ampliado.

La auditoría comprueba los vectores, la paginación de los PDF y un pasaje de cada ficha.

La búsqueda utiliza una instantánea de solo lectura del catálogo. Las huellas del catálogo permiten detectar cambios entre ejecuciones. En caso de empate, aparece primero la ficha con el identificador menor.
