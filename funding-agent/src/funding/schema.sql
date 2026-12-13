CREATE SCHEMA IF NOT EXISTS funding;

CREATE TABLE IF NOT EXISTS funding.condition (
    id text PRIMARY KEY,
    record_id bigint NOT NULL
);
CREATE TABLE IF NOT EXISTS funding.question (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    text text NOT NULL,
    is_general boolean NOT NULL DEFAULT false
);
ALTER TABLE funding.question ADD COLUMN IF NOT EXISTS is_general boolean NOT NULL DEFAULT false;

CREATE TABLE IF NOT EXISTS funding.question_condition (
    question_id bigint NOT NULL REFERENCES funding.question(id) ON DELETE CASCADE,
    condition_id text NOT NULL REFERENCES funding.condition(id) ON DELETE CASCADE,
    PRIMARY KEY (question_id, condition_id)
);
