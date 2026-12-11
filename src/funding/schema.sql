CREATE SCHEMA IF NOT EXISTS funding;

CREATE TABLE IF NOT EXISTS funding.condition (
    id text PRIMARY KEY,
    record_id bigint NOT NULL,
    text text NOT NULL
);
CREATE TABLE IF NOT EXISTS funding.question (
    id bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    text text NOT NULL,
    coverage integer NOT NULL
);
CREATE TABLE IF NOT EXISTS funding.question_condition (
    question_id bigint NOT NULL REFERENCES funding.question(id) ON DELETE CASCADE,
    condition_id text NOT NULL REFERENCES funding.condition(id) ON DELETE CASCADE,
    PRIMARY KEY (question_id, condition_id)
);
