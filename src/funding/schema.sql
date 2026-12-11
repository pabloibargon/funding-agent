CREATE SCHEMA IF NOT EXISTS funding;

-- A single atomically replaceable offline artifact. The generic tables are read-only.
CREATE TABLE IF NOT EXISTS funding.questionnaire (
    id integer PRIMARY KEY CHECK (id = 1),
    field text NOT NULL,
    generated_at timestamptz NOT NULL DEFAULT now(),
    payload jsonb NOT NULL
);
