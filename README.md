# Funding Agent

Funding Agent te ayuda a buscar financiación para un proyecto. A partir de tu descripción y de las respuestas a un cuestionario, ordena las convocatorias y señala qué requisitos parecen cumplirse y cuáles quedan por comprobar. También puedes preguntar por una convocatoria concreta y leer los pasajes en los que se basa la respuesta.

El [catálogo de ejemplo](database/) reúne 494 convocatorias de seis portales que [Crawlstr](crawlstr/) recopiló en diciembre de 2026.

## Primera búsqueda con Docker

Necesitas Git, Docker y el complemento Compose. La primera vez, Ollama descarga los modelos EmbeddingGemma, LFM3 y D1 (unos 3,7 GB en total). La descarga puede tardar varios minutos.

```sh
git clone --recurse-submodules https://github.com/pabloibargon/funding-agent.git
cd funding-agent
docker compose up --build
```

Si ya tienes el repositorio, ejecuta `git submodule update --init --recursive` en la raíz y después `docker compose up --build`. Puedes seguir el arranque desde otra terminal con `docker compose logs -f app db-init`.

Cuando Streamlit esté listo, abre [localhost:8501](http://localhost:8501). Describe tu proyecto, responde las preguntas que puedas y pulsa **Find funding opportunities**.

## Cómo leer las recomendaciones

La aplicación descarta las convocatorias en las que detecta una incompatibilidad. Para las demás, muestra una valoración provisional según tu perfil y los requisitos que ha podido extraer.

| Estado | Qué significa |
| --- | --- |
| **Apparently eligible** | La aplicación ha podido evaluar los requisitos aplicables y no ha detectado incumplimientos. |
| **Preliminarily eligible** | Quedan condiciones por comprobar. Algunas se pueden aclarar con preguntas adicionales. |
| **Uncertain** | Faltan datos sobre los requisitos o ninguna de las condiciones extraídas se aplica a tu caso. |

Al abrir una convocatoria, puedes preguntar, por ejemplo, qué gastos cubre la ayuda. El chat consulta el resumen, la ficha y los documentos vinculados en exclusiva a esa convocatoria.

El chat usa los tres últimos turnos para interpretar preguntas de seguimiento. Las citas proceden de las fuentes y reproducen el texto original.

## Configuración de Docker

Solo la interfaz está disponible en el equipo local. PostgreSQL y Ollama se comunican con la aplicación por la red interna de Docker. Al detener los servicios con `docker compose down`, los volúmenes conservan el catálogo y los modelos. Para volver a arrancar, basta con `docker compose up -d`.

Puedes ajustar estas opciones en un archivo `.env` en la raíz del repositorio.

| Variable | Valor inicial | Efecto |
| --- | --- | --- |
| `LOAD_SAMPLE` | `1` | Restaura la copia al inicializar un volumen nuevo. Con `0` crea las tablas vacías. Se respeta cualquier catálogo ya inicializado. |
| `APP_PORT` | `8501` | Puerto local de Streamlit. |
| `FUNDING_TOP_K` | `10` | Convocatorias que se evalúan por búsqueda. Con Python, la configuración local usa 100, lo que puede tardar más en CPU. |
| `POSTGRES_PASSWORD` | `funding` | Contraseña interna de PostgreSQL. Elígela antes de crear el volumen y consérvala en los siguientes arranques. |

## Crear tu propio catálogo

El catálogo de ejemplo ya incluye 129 preguntas. Si prefieres recopilar otras convocatorias, puedes crear un proyecto de Compose independiente en el puerto 8502. Así conservas los datos de ejemplo.

Por defecto, Crawlstr recorre el portal europeo Funding & Tenders según la [configuración de la aplicación](funding-agent/src/funding/config.yml). Después, Qwen3.5 genera el cuestionario a partir de los requisitos de participación que ha encontrado Crawlstr. Ambos pasos descargan modelos adicionales la primera vez.

```sh
export COMPOSE_PROJECT_NAME=funding-local LOAD_SAMPLE=0 APP_PORT=8502
docker compose up -d db ollama
docker compose run --rm --build crawler
docker compose run --rm --build questionnaire
docker compose up --build -d app
```

Para usar otro portal, prepara `fuente.yml` con el [formato de Crawlstr](crawlstr/README.md) e incluye `Eligibility criteria` en `agent.extraction`. Sustituye la línea que ejecuta `crawler` por este comando.

```sh
docker compose run --rm --build -v "$PWD/fuente.yml:/tmp/fuente.yml:ro" crawler crawl /tmp/fuente.yml
```

Abre [localhost:8502](http://localhost:8502) para explorar el nuevo catálogo. Para volver al de ejemplo, ejecuta `docker compose down` y después `unset COMPOSE_PROJECT_NAME LOAD_SAMPLE APP_PORT` en la misma terminal.

## Ejecución con Python

Si ya tienes el submódulo Crawlstr, PostgreSQL con el catálogo y Ollama con los modelos configurados, puedes iniciar la aplicación desde la raíz con [uv](https://docs.astral.sh/uv/).

```sh
cd funding-agent
uv sync
uv run python -m funding app
```

Para generar un cuestionario a partir de los requisitos del catálogo, ejecuta `uv run python -m funding questionnaire` desde `funding-agent/`. Las preguntas comunes aparecen al principio de la búsqueda. Las más específicas ayudan a aclarar condiciones pendientes.

Para generar el cuestionario hace falta al menos una condición de partida. Abre una sesión nueva de Streamlit para ver las preguntas.

Puedes indicar otro archivo con `--config RUTA` antes del subcomando. Las opciones `questionnaire_model` y `questionnaire_context` afectan solo a la generación del cuestionario.

## Pruebas unitarias

Desde la raíz del repositorio puedes ejecutar las pruebas de citas, elegibilidad y cuestionarios de Funding Agent y las de procesamiento de texto de Crawlstr.

```sh
(cd funding-agent && uv run poe test tests/test_citations.py tests/test_preliminary.py tests/test_questionnaire.py)
(cd crawlstr && uv run poe test tests/test_content.py)
```

## Evaluación y documentación

La [evaluación de seis fuentes](evaluation/analysis/benchmarks/panel/) compara la extracción, la búsqueda y las recomendaciones en cuatro idiomas. En [Evaluación](evaluation/) encontrarás los demás experimentos y en [docs](docs/) la memoria del proyecto.
