CREATE SCHEMA IF NOT EXISTS raw;

CREATE TABLE IF NOT EXISTS raw.smard_hourly (
    series_id   integer     NOT NULL,
    ts_utc      timestamptz NOT NULL,
    value       numeric,
    loaded_at   timestamptz NOT NULL DEFAULT now(),
    PRIMARY KEY (series_id, ts_utc)
);