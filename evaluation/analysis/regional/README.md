# Recuperación e ingesta regional

Ejecuta estos comandos desde la raíz de la memoria con el entorno de Crawlstr instalado. La muestra parte de 12 direcciones públicas conocidas de fichas de ACCIÓ y SPRI. Evalúa la ingesta y la recuperación, sin evaluar el descubrimiento autónomo de listados. Las páginas actuales pueden diferir de las indexadas el 14 de diciembre de 2026.

```sh
python3 evaluation/analysis/regional/evaluate.py
python3 evaluation/analysis/regional/check.py
```

Estos comandos solo leen la ejecución guardada. Para una nueva ejecución se necesitan PostgreSQL y Ollama. Utiliza una base independiente o la instancia de convocatorias prevista mediante `CRAWLSTR_POSTGRES_DSN`. Los siguientes comandos escriben los registros regionales y enriquecen los dos grupos de fuentes. La ingesta omite las direcciones existentes salvo que se solicite `--refresh SLUG`. El enriquecimiento sustituye los metadatos del grupo de fuentes seleccionado y se detiene si el grupo está ampliado o incompleto.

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

La auditoría comprueba los vectores de secciones y documentos, la paginación de los PDF y un pasaje seleccionado por registro. Los marcadores seleccionados son referencias para el diagnóstico y no constituyen una anotación completa de elegibilidad. Un cambio en una página puede requerir otro marcador. Las consultas regionales fueron redactadas por el asistente en cuatro lenguas antes de la evaluación y son independientes de la revisión del autor de los casos anteriores.

Los dos últimos comandos sustituyen los resultados archivados. Para reproducir la búsqueda en el catálogo completo, utiliza los mismos 494 resúmenes e identificadores de `../benchmarks/regional/catalogue.jsonl`. Una base nueva con solo estos 12 registros carecerá de los objetivos y distractores originales. La evaluación utiliza una instantánea de solo lectura y reconstruye los vectores en memoria sin sobrescribir los almacenados. Las huellas del catálogo permiten detectar diferencias entre ejecuciones. Los empates se resuelven por identificador ascendente. Las 48 consultas anteriores se ejecutan sobre las mismas candidatas que las 48 nuevas. No combines las puntuaciones de la evaluación reducida de 24 candidatas con las del catálogo completo.

En esta captura, el descubrimiento de esquemas en catalán no conservó etiquetas y el proceso se detuvo durante la extracción de evidencias. Se reanudó la extracción de los registros pendientes con el mismo selector, los mismos umbrales y el mismo modelo. Para repetir el proceso completo, ejecuta `ingest.py metadata ca`.
