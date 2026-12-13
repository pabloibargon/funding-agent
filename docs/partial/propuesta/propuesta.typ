#import "template.typ": template

#show: template.with(
  subject: "Máster Universitario en Ciencia de Datos",
  title: "Sistema Multiagente Inteligente para la Extracción y Consulta de Convocatorias de Financiación Pública",
  subtitle: "Propuesta y Planificación de Trabajo de Fin de Máster (TFM)",
  author: "Pablo Ibarlucea",
  date: datetime.today(),
  lang: "es",
  region: "es",
)

// Estilos de realce acordes a la identidad UOC
#let uoc-marine = rgb("#000078")
#let uoc-aqua = rgb("#73edff")
#let uoc-light-bg = rgb("#f0f8ff")

#let callout(
  title: "",
  body,
  stroke-color: rgb("#bbf7d0"),
  bg-color: rgb("#f0fdf4"),
) = block(
  fill: bg-color,
  inset: 11pt,
  radius: 4pt,
  stroke: 1pt + stroke-color,
  width: 100%,
  spacing: 1.2em,
)[
  #if title != "" [*#title* \ #v(2pt)]
  #body
]

= Título del Proyecto

*Sistema Multiagente Inteligente para la Extracción, Análisis, Matching y Consulta Conversacional Confiable de Convocatorias de Financiación Pública (EU Funding, CDTI y SPRI)*

= Palabras Clave

#callout(stroke-color: rgb("#c7d2fe"), bg-color: uoc-light-bg)[
  *Keywords:* Multi-Agent Systems; Retrieval-Augmented Generation (RAG); Web Scraping; Natural Language Processing (NLP); Public Grants Matching; Conversational AI; Source Grounding; Information Extraction.
]

= Resumen de la Propuesta

El presente Trabajo de Fin de Máster aborda la problemática de la dispersión, complejidad y sobrecarga de información que sufren empresas, centros tecnológicos y grupos de investigación al identificar y analizar convocatorias de ayudas públicas. Se propone el diseño, implementación y evaluación experimental de un *sistema cooperativo multiagente* que automatiza el ciclo integral de vigilancia y explotación informativa de fuentes oficiales europeas (_EU Funding & Tenders Portal_), nacionales (_CDTI_) y autonómicas (_SPRI_).

El sistema se compone de cuatro módulos funcionales interconectados:
+ *Agentes de Rastreo e Ingesta:* Extracción automatizada y resiliente desde portales web y parsing profundo de documentos no estructurados (PDFs con bases reguladoras y anexos).
+ *Agentes de Procesamiento y Síntesis NLP:* Normalización, estructuración y extracción de entidades críticas (criterios de elegibilidad, plazos, intensidades de ayuda y presupuestos) hacia esquemas estructurados.
+ *Motor de Matching Ponderado:* Algoritmo de emparejamiento semántico y reglas dinámicas que compara el perfil de la entidad solicitante con los requisitos de las convocatorias disponibles.
+ *Agente Conversacional Garantista (Grounded RAG):* Módulo de diálogo capaz de responder consultas específicas garantizando fidelidad factual mediante citas y enlaces directos a los extractos documentales oficiales, mitigando alucinaciones.

Al finalizar el trabajo se entregará un prototipo funcional validado de extremo a extremo, evaluando empíricamente su precisión extractiva, la calidad del matching y la veracidad de las respuestas generadas.

= Justificación

La captación de financiación pública no reembolsable y préstamos bonificados representa un motor estratégico para la I+D+i. Sin embargo, la heterogeneidad de los portales gubernamentales, la densidad del lenguaje administrativo-jurídico y la dispersión documental generan una barrera de entrada crítica. Las pequeñas y medianas empresas (PYMEs) y los investigadores noveles quedan en clara desventaja competitiva al carecer de departamentos dedicados a la vigilancia de ayudas.

En el plano científico-tecnológico, este proyecto profundiza en la combinación de *arquitecturas multiagente colaborativas*, modelos de lenguaje grande (LLMs) y técnicas avanzadas de *Generación Aumentada por Recuperación (RAG)* orientadas a dominios de alta exigencia de precisión. Proporcionar un sistema garantista donde cada afirmación esté anclada a la fuente original resuelve uno de los mayores desafíos actuales de la IA generativa aplicada al sector público y empresarial.

= Motivación

La motivación del proyecto radica en resolver una necesidad operativa real en los departamentos de innovación: la monitorización y cribado manual de convocatorias consume decenas de horas mensuales de escaso valor añadido y alto riesgo de pérdida de oportunidades. Desde la perspectiva formativa, el proyecto permite consolidar y aplicar de forma integrada las competencias adquiridas en el Máster: procesamiento de lenguaje natural, orquestación de agentes inteligentes, desarrollo de software escalable y evaluación rigurosa bajo principios éticos y de sostenibilidad.

= Hipótesis y Preguntas de Investigación

#callout(
  title: "Hipótesis Principal",
  stroke-color: rgb("#fde68a"),
  bg-color: rgb("#fffbeb"),
)[
  Un sistema multiagente inteligente que articula rastreo modular, síntesis mediante NLP, matching multicriterio ponderado y consulta conversacional RAG anclada a fuentes oficiales reduce drásticamente el tiempo de análisis de convocatorias y maximiza la precisión en la identificación de ayudas idóneas respecto al proceso manual.
]

*Preguntas de investigación (PI):*
- *PI1:* ¿Cómo diseñar una arquitectura modular de crawling capaz de adaptarse de forma desacoplada y resiliente a cambios estructurales en portales heterogéneos (EU Funding, CDTI, SPRI)?
- *PI2:* ¿Qué estrategias de fragmentación semántica e indexación vectorial permiten extraer de manera fiable los criterios de elegibilidad desde anexos y PDFs normativos extensos?
- *PI3:* ¿En qué medida una interfaz conversacional garantista basada en RAG con trazabilidad documental estricta previene las alucinaciones en consultas regulatorias complejas?

= Objetivos del Proyecto

== Objetivo Principal
Diseñar, implementar y evaluar un sistema inteligente multiagente colaborativo para la recolección, síntesis, emparejamiento personalizado y consulta conversacional garantista sobre convocatorias de financiación pública procedentes de portales oficiales europeos, nacionales y regionales.

== Objetivos Específicos

+ *Desarrollo del Subsistema Crawler Modular:*
  - Implementar agentes de recolección basados en _Scrapy_ y _Selenium/Playwright_ adaptados a _EU Funding & Tenders_, _CDTI_ y _SPRI_.
  - Extraer metadatos fundamentales: fechas límite, presupuesto, intensidad, tipología de beneficiario y áreas temáticas.
  - Implementar agentes de parsing documental para PDFs oficiales y bases reguladoras mediante _PyPDF_, _pdfplumber_ y _BeautifulSoup_.

+ *Procesamiento, Estructuración y Síntesis NLP:*
  - Diseñar un pipeline de procesamiento del lenguaje natural para transformar texto normativo no estructurado en esquemas JSON estructurados.
  - Generar resúmenes ejecutivos automáticos focalizados en requisitos de participación y exclusiones.

+ *Motor de Matching Ponderado y Perfilado:*
  - Diseñar un algoritmo híbrido (semántico y basado en reglas) que compare el perfil organizacional (CNAE, tamaño, proyectos previos, capacidad financiera) con los requisitos de las ayudas.
  - Incorporar pesos dinámicos y cuestionarios de refinamiento interactivo.

+ *Módulo Conversacional Garantista:*
  - Desarrollar un agente de preguntas y respuestas basado en RAG que fundamente cada afirmación con la cita exacta (página, sección y enlace web) del documento fuente.
  - Establecer guardrails que restrinjan la respuesta estrictamente a la evidencia recuperada.

+ *Evaluación Experimental:*
  - Evaluar cuantitativamente la precisión de extracción, métricas de calidad RAG (_Faithfulness_, _Answer Relevance_) y la exactitud del algoritmo de matching sobre un corpus de prueba real.

= Metodología de Trabajo e Investigación

== Estrategia de Investigación
De acuerdo con la clasificación metodológica expuesta por @oates2006, el trabajo sigue la estrategia de *Diseño y Creación* (_Design and Creation_), combinada con una fase sistemática de *Evaluación Empírica Cuantitativa y Cualitativa*.

- *Ciclo de Diseño y Creación:* Se desarrollará un artefacto tecnológico funcional mediante iteraciones sucesivas de especificación de requisitos, diseño de la arquitectura multiagente, codificación y pruebas.
- *Generación y Análisis de Datos:*
  - *Cuantitativos:* Tasa de éxito en la recolección web, métricas de precisión y exhaustividad (_Precision_, _Recall_, $F_1$) en la extracción de campos estructurados, ranking del motor de matching y métricas de evaluación RAG (_Faithfulness_ y _Answer Relevance_).
  - *Cualitativos:* Auditoría de la trazabilidad documental, verificación de la ausencia de alucinaciones y coherencia de las respuestas generadas por el agente conversacional.

== Metodología de Desarrollo y Fases
Se empleará una metodología ágil e incremental orientada a prototipos:

#table(
  stroke: 0.5pt + rgb("#cbd5e1"),
  columns: (1fr, 3.2fr),
  table.header([*Fase / Iteración*], [*Foco Técnico y Entregables*]),
  [Iteración 1],
  [Infraestructura base, scrapers modulares (Scrapy/Selenium) y parser de anexos/PDFs.],

  [Iteración 2],
  [Pipeline NLP: chunking jerárquico, extracción de entidades y estructuración en JSON.],

  [Iteración 3],
  [Base de datos vectorial (pgvector/Qdrant) y motor híbrido de matching ponderado.],

  [Iteración 4],
  [Agente conversacional con guardrails de verificación, citas y anclaje estricto a fuentes.],

  [Iteración 5],
  [Integración global del sistema multiagente, benchmarks de rendimiento, evaluación final y memoria.],
)

== Stack Tecnológico Previsto
- *Lenguaje principal:* Python 3.11+.
- *Extracción y Scraping:* Scrapy, Selenium/Playwright, BeautifulSoup4, pdfplumber.
- *Orquestación Multiagente y LLM:* LangChain, LangGraph o CrewAI.
- *Almacenamiento y Búsqueda Vectorial:* PostgreSQL (con extensión _pgvector_) o Qdrant / ChromaDB.
- *Evaluación y Testing:* Ragas, Scikit-learn, PyTest.

= Compromiso Ético y Global (CCEG) y Objetivos de Desarrollo Sostenible (ODS)

El trabajo integra las tres dimensiones del CCEG promovidas por la UOC en alineación con la Agenda 2030:

== Dimensión I: Sostenibilidad y ODS Vinculados
- *ODS 9 (Industria, Innovación e Infraestructura) y ODS 8 (Trabajo Decente y Crecimiento Económico):* Democratiza el acceso a subvenciones para PYMEs y entidades sin recursos para consultoría externa, fomentando la competitividad del tejido productivo.
- *Green AI:* Se priorizará el uso de modelos compactos y eficientes para embeddings e inferencia, minimizando la huella energética computacional frente al uso indiscriminado de modelos sobredimensionados.

== Dimensión II: Comportamiento Ético y Responsabilidad Social
- *Extracción Responsable (_Ethical Scraping_):* Cumplimiento estricto del archivo `robots.txt`, limitación de frecuencia de peticiones (_rate limiting_) y preservación de la disponibilidad de los servidores públicos.
- *Transparencia y Trazabilidad:* Enfoque garantista: el sistema no emitirá recomendaciones sin soporte explícito en el pliego normativo, incluyendo enlaces y citas a la fuente original para verificación humana directa.

== Dimensión III: Diversidad y Derechos Humanos
- *Accesibilidad:* Reducción de la brecha burocrática y lingüística al traducir la jerga administrativa a resúmenes comprensibles para cualquier solicitante.
- *Imparcialidad:* Los algoritmos de matching se basan exclusivamente en criterios técnicos y jurídicos de elegibilidad, previniendo sesgos de cualquier índole.

= Planificación del Proyecto y Dedicación

== Desglose de Tareas del Proyecto

La ejecución del trabajo se estructura en una serie de tareas secuenciales e interconectadas que cubren desde la conceptualización teórica hasta la validación empírica y la redacción académica final. A continuación se detalla la descripción de cada tarea junto a su dedicación estimada en horas lectivas (acumulando un total de *300 horas*, equivalentes a los 12 créditos ECTS de la asignatura):

#table(
  columns: (0.9fr, 2.7fr, 1fr, 1.2fr),
  stroke: 0.5pt + rgb("#cbd5e1"),
  table.header(
    [*Tarea*],
    [*Descripción y Entregables*],
    [*Dedicación*],
    [*Periodo Estimado*],
  ),
  [Tarea 1],
  [Definición de la propuesta, refinamiento de objetivos, hipótesis y especificación de requisitos técnicos.],
  [20 h],
  [Semanas 1 -- 2],

  [Tarea 2],
  [Investigación del estado del arte y marco conceptual (sistemas multiagente, RAG, NLP normativo y metodología científica).],
  [45 h],
  [Semanas 2 -- 5],

  [Tarea 3],
  [Desarrollo del subsistema crawler modular (EU Funding, CDTI, SPRI) y parsing de bases reguladoras en PDF.],
  [50 h],
  [Semanas 5 -- 8],

  [Tarea 4],
  [Implementación del pipeline NLP de estructuración semántica, síntesis automática e indexación vectorial.],
  [45 h],
  [Semanas 8 -- 10],

  [Tarea 5],
  [Diseño e implementación del motor de matching ponderado y perfilado de solicitantes.],
  [35 h],
  [Semanas 10 -- 12],

  [Tarea 6],
  [Desarrollo del agente conversacional garantista con trazabilidad documental, citas normativas y guardrails.],
  [40 h],
  [Semanas 11 -- 13],

  [Tarea 7],
  [Evaluación experimental integral: pruebas cuantitativas de extracción, métricas de fidelidad RAG y validación de matching.],
  [25 h],
  [Semanas 13 -- 14],

  [Tarea 8],
  [Redacción de la memoria del TFM, consolidación del repositorio de código y preparación del material de defensa.],
  [40 h],
  [Semanas 13 -- 16],
)

== Estimación de Dedicación Global y Recursos

La carga global de trabajo está dimensionada exactamente en *300 horas lectivas*, distribuidas a lo largo de las 16 semanas del semestre académico (una dedicación media aproximada de 18 a 20 horas semanales). Los recursos necesarios comprenden:
- Entorno de desarrollo local/servidor con Python 3.11+, Git y dependencias de web scraping.
- Motor de almacenamiento y búsqueda vectorial desacoplado (PostgreSQL con _pgvector_ o _Qdrant_).
- Acceso a APIs de modelos de lenguaje o entornos locales de inferencia eficiente (_Ollama_ / _vLLM_).

== Gestión de Riesgos y Plan de Contingencia

A fin de garantizar la viabilidad y cumplimiento de los plazos del proyecto, se contemplan los siguientes riesgos técnicos y sus medidas mitigadoras:

+ *Riesgo 1: Modificaciones en la estructura HTML/DOM de los portales web oficiales (EU Funding, CDTI, SPRI).*
  - _Probabilidad:_ Media | _Impacto:_ Alto.
  - _Mitigación:_ Arquitectura de scrapers modulares desacoplados, selectores basados en atributos semánticos y mecanismos de alerta temprana ante fallos de parseo.

+ *Riesgo 2: Generación de respuestas imprecisas o alucinaciones por parte del agente conversacional.*
  - _Probabilidad:_ Media | _Impacto:_ Crítico.
  - _Mitigación:_ Implementación de un pipeline RAG garantista con guardrails semánticos estrictos: el agente solo responde si existe evidencia explícita en los fragmentos indexados, incluyendo cita de página y enlace a la fuente oficial.

+ *Riesgo 3: Heterogeneidad y dificultad en la extracción de texto en anexos PDF no estructurados o escaneados.*
  - _Probabilidad:_ Media | _Impacto:_ Medio.
  - _Mitigación:_ Integración secuencial de librerías de parsing (_pdfplumber_, _PyPDF_) con fallback a técnicas de OCR (_Tesseract_) en documentos sin capa de texto seleccionable.

+ *Riesgo 4: Limitaciones de cuota o latencia en el uso de LLMs comerciales.*
  - _Probabilidad:_ Baja | _Impacto:_ Medio.
  - _Mitigación:_ Compatibilidad del stack orquestador con modelos _open-source_ compactos desplegables localmente para tareas de clasificación y estructuración intermedia.

#bibliography(
  "references.bib",
  title: "Referencias Bibliográficas",
  style: "apa",
)
