CREATE SCHEMA IF NOT EXISTS funding;

CREATE TABLE IF NOT EXISTS funding.questionnaire_version (
    id integer PRIMARY KEY CHECK (id = 1),
    field text NOT NULL,
    record_count integer NOT NULL,
    generated_at timestamptz NOT NULL DEFAULT now()
);
CREATE TABLE IF NOT EXISTS funding.condition (
    id text PRIMARY KEY,
    record_id bigint NOT NULL,
    text text NOT NULL,
    disposition text NOT NULL CHECK (disposition IN ('covered', 'not_askable', 'unmapped'))
);
CREATE TABLE IF NOT EXISTS funding.cluster (
    id integer PRIMARY KEY
);
CREATE TABLE IF NOT EXISTS funding.cluster_condition (
    cluster_id integer NOT NULL REFERENCES funding.cluster(id) ON DELETE CASCADE,
    condition_id text NOT NULL REFERENCES funding.condition(id) ON DELETE CASCADE,
    PRIMARY KEY (cluster_id, condition_id)
);
CREATE TABLE IF NOT EXISTS funding.question (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    text text NOT NULL,
    coverage double precision NOT NULL
);
CREATE TABLE IF NOT EXISTS funding.question_condition (
    question_id bigint NOT NULL REFERENCES funding.question(id) ON DELETE CASCADE,
    condition_id text NOT NULL REFERENCES funding.condition(id) ON DELETE CASCADE,
    PRIMARY KEY (question_id, condition_id)
);
