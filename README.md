# Funding Agent

Funding Agent relaciona los perfiles de los solicitantes con oportunidades de financiación a partir de los registros recopilados por [Crawlstr](crawlstr/). La aplicación se encuentra en [funding-agent](funding-agent/) y la documentación del proyecto en [docs](docs/).

## Usar la aplicación con Docker

Con Git, Docker y el complemento Compose puedes probar la aplicación con el catálogo incluido. Si ya tienes el repositorio, ejecuta `git submodule update --init --recursive` en la raíz y pasa al último comando.

```sh
git clone --recurse-submodules https://github.com/pabloibargon/funding-agent.git
cd funding-agent
docker compose up --build
```

Abre [http://localhost:8501](http://localhost:8501) cuando Streamlit anuncie que está listo. Describe el proyecto, responde las preguntas que conozcas y pulsa **Find funding opportunities**. Puedes elegir una convocatoria para consultar sus requisitos y hacer preguntas sobre los textos recuperados.

En el primer arranque se restaura el [catálogo de seis fuentes](database/) con 494 registros y 129 preguntas. Ollama descarga EmbeddingGemma, LFM3 y D1 en tiempo de ejecución, unos 3,7 GB en total. La descarga puede tardar varios minutos. Los modelos y la base de datos se conservan en volúmenes de Docker al ejecutar `docker compose down`. Para volver a iniciar el servicio basta con `docker compose up -d`. Consulta el progreso con `docker compose logs -f app db-init`.

La configuración está pensada para uso local. Solo se publica la interfaz en la dirección de bucle local. PostgreSQL y Ollama se comunican con la aplicación por la red interna. Puedes definir las siguientes variables en un archivo `.env` en la raíz.

| Variable | Valor inicial | Efecto |
| --- | --- | --- |
| `LOAD_SAMPLE` | `1` | Restaura la copia al inicializar un volumen nuevo. Con `0` crea las tablas vacías. Se respeta cualquier catálogo ya inicializado. |
| `APP_PORT` | `8501` | Puerto local de Streamlit. |
| `FUNDING_TOP_K` | `10` | Número de candidatas a evaluar por consulta. El valor reducido limita la espera en CPU. El archivo de configuración local utiliza 100. |
| `POSTGRES_PASSWORD` | `funding` | Contraseña interna de PostgreSQL. Elígela antes de crear el volumen y consérvala en los siguientes arranques. |

### Recopilar datos y generar preguntas

Estas tareas son opcionales. Para trabajar desde cero sin alterar el catálogo de prueba, el siguiente ejemplo utiliza otro proyecto Compose y otro puerto. El primer comando solo arranca los servicios de datos. El segundo construye la imagen de Crawlstr con Chromium y procesa el portal europeo configurado en [config.yml](funding-agent/src/funding/config.yml).

```sh
export COMPOSE_PROJECT_NAME=funding-local LOAD_SAMPLE=0 APP_PORT=8502
docker compose up -d db ollama
docker compose run --rm --build crawler
docker compose run --rm --build questionnaire
docker compose up --build -d app
```

Para otra fuente, sustituye el comando de rastreo por el siguiente. El archivo debe seguir el [formato de Crawlstr](crawlstr/README.md) y usar `Eligibility criteria` como campo de extracción. Compose conecta los clientes con sus propios servicios PostgreSQL y Ollama.

```sh
docker compose run --rm --build -v "$PWD/fuente.yml:/tmp/fuente.yml:ro" crawler crawl /tmp/fuente.yml
```

El rastreo guarda los recorridos y descarga el modelo de extracción de entidades cuando se utiliza. El generador de preguntas descarga Qwen3.5 de cuatro mil millones de parámetros y necesita condiciones de elegibilidad extraídas. Una vez regenerado el cuestionario, abre una sesión nueva de Streamlit. Si utilizaste el proyecto independiente, ejecuta `docker compose down` y `unset COMPOSE_PROJECT_NAME LOAD_SAMPLE APP_PORT` para volver a la configuración inicial.

## Ejecución local con Python

Desde la raíz del repositorio, con el submódulo Crawlstr inicializado y los servicios PostgreSQL y Ollama configurados y en ejecución:

```sh
cd funding-agent
uv sync
uv run python -m funding questionnaire
uv run python -m funding app
```

El comando de cuestionario descubre atributos del solicitante a partir de distintos fragmentos de elegibilidad, formula y valida preguntas en contexto, consolida las relaciones de respuesta evaluadas directamente y ordena las preguntas generales reutilizables entre distintos conjuntos de condiciones. Las preguntas restantes se utilizan para solicitar información adicional. Las preguntas y sus enlaces a condiciones se sustituyen de forma atómica en PostgreSQL tras completar la generación.

Las preguntas existentes se conservan si falla la generación o si las condiciones de origen han cambiado al comprobarlas antes de guardar. Se rechaza un conjunto de origen vacío y se admite un banco válido vacío. Reinicia las sesiones de Streamlit existentes después de regenerar el cuestionario.

El progreso y las preguntas generales seleccionadas se registran en el nivel INFO. Utiliza `uv run python -m funding --verbose questionnaire` para consultar las decisiones individuales sobre campos, preguntas y pares. Para seleccionar otro archivo YAML, añade `--config PATH` antes del comando. El cuestionario utiliza `questionnaire_model` y `questionnaire_context` de la configuración. La evaluación de elegibilidad y las preguntas y respuestas conservan sus propios modelos. Las preguntas, las relaciones y las puntuaciones de generalidad generadas por el modelo son aproximadas y pueden omitir o clasificar incorrectamente algunos datos. Los enlaces a condiciones describen relevancia inferida.

## Pruebas

Ambos proyectos utilizan Poe the Poet. Desde la raíz del repositorio con el submódulo inicializado, ejecuta las comprobaciones de Ruff, el formato, el análisis de tipos con ty y las pruebas de pytest.

```sh
(cd crawlstr && uv run --locked poe check)
(cd funding-agent && uv run --locked poe check)
```

Dentro de cada proyecto puedes ejecutar las tareas por separado con `uv run poe lint`, `uv run poe format-check`, `uv run poe typecheck` y `uv run poe test`. Para aplicar el formato utiliza `uv run poe format`.

Ambas suites utilizan ejemplos de convocatorias públicas. Las pruebas del navegador sirven HTML en la interfaz local o cargan archivos locales. Las pruebas de modelos utilizan clientes locales de Ollama y las de PostgreSQL emplean pgvector. Las pruebas cuyos servicios no están disponibles se indican como omitidas. Una respuesta que incumpla el comportamiento comprobado hace fallar la prueba.

- Crawlstr utiliza Chromium. Instálalo desde el submódulo con `uv run playwright install chromium`. Las pruebas utilizan `crawlstr-d1:16k` si está instalado y, en caso contrario, `d1:2b`. Define `CRAWLSTR_TEST_MODEL` para elegir otro modelo compatible. Las pruebas de base de datos crean un esquema en una transacción que siempre se revierte. Define `CRAWLSTR_TEST_DSN` para elegir otra base de datos.
- Funding Agent utiliza una base de datos temporal para las pruebas de cuestionario y recuperación. Define `FUNDING_TEST_DSN` con una conexión PostgreSQL que tenga permiso para crear una base de datos y habilitar pgvector. Por defecto se utiliza el servidor local configurado. La prueba elimina únicamente la base de datos que ha creado.
- Para ejecutar solo las pruebas sin servicios de Funding Agent, ejecuta `uv run poe test --ignore=tests/test_services.py --ignore=tests/test_store.py` en su directorio.

La [evaluación de seis fuentes](evaluation/analysis/benchmarks/panel/README.md) contiene los datos anotados y las instrucciones para reproducir los resultados.

## Elegibilidad

Las oportunidades sin incompatibilidades confirmadas y con al menos una condición pendiente se muestran como **Preliminarily eligible**. Sus condiciones pendientes permanecen visibles y pueden dar lugar a preguntas adicionales. **Uncertain** se reserva para los registros sin evidencias de elegibilidad extraídas o con condiciones que no son aplicables. **Apparently eligible** indica que las condiciones extraídas se han resuelto sin confirmar ningún incumplimiento. Son valoraciones provisionales basadas en la evidencia disponible y en el perfil del solicitante.

## Preguntas sobre una convocatoria

El chat se limita a la oportunidad seleccionada. La recuperación incluye siempre su resumen y ordena sus fragmentos HTML y los documentos enlazados en exclusiva. Se excluyen los documentos enlazados desde varios registros porque el enlace por sí solo no establece qué disposiciones se aplican a cada convocatoria. Esto reduce la cobertura de documentos compartidos. Un enlace exclusivo tampoco demuestra la aplicabilidad. El modelo de decisión debe comprobar si el texto se aplica al resumen seleccionado, además de su relevancia y respaldo factual. Este filtro no garantiza la precisión semántica.

Los tres últimos turnos del chat de la oportunidad pueden utilizarse para resolver referencias antes de recuperar información. La conversación no constituye evidencia documental. Las citas deben coincidir con un fragmento contiguo de la fuente, admitiendo únicamente diferencias de espacios, y muestran el texto original. Las afirmaciones respaldadas se conservan aunque se rechacen otras. La interfaz indica las respuestas parciales y se abstiene si no se conserva ninguna afirmación. Los tiempos de cada fase y los motivos de rechazo se registran sin guardar el texto de la pregunta ni de las evidencias.

Reinicia las sesiones de Streamlit existentes después de actualizar.
