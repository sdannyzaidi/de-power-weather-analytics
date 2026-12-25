-- Question: When are prices negative, and how often?
SELECT
    COUNT(*) AS total_hours,
    COUNT(*) FILTER (WHERE sh.value < 0) AS negative_hours,
    ROUND(100.0 * COUNT(*) FILTER (WHERE sh.value < 0) / NULLIF(COUNT(*), 0), 2) AS pct_negative_hours,
    ROUND(AVG(sh.value) FILTER (WHERE sh.value < 0), 2) AS average_negative_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin';

-- Question: Negative hours by month
SELECT
    EXTRACT(MONTH FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') AS berlin_month,
    COUNT(*) AS total_hours,
    COUNT(*) FILTER (WHERE sh.value < 0) AS negative_hours,
    ROUND(AVG(sh.value) FILTER (WHERE sh.value < 0), 2) AS average_negative_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY berlin_month
ORDER BY negative_hours DESC;

-- Question: Negative hours per hour, 0 to 23
SELECT
    EXTRACT(HOUR FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') AS berlin_hour,
    COUNT(*) FILTER (WHERE sh.value < 0) AS negative_hours,
    ROUND(AVG(sh.value) FILTER (WHERE sh.value < 0), 2) AS average_negative_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY berlin_hour
ORDER BY negative_hours DESC;

-- Question 3: when were day-ahead prices negative in 2025, and how often?
--
-- Answer:
--   Negative hours: 573 of 8,760 (6.54 %)
--   Average price in those hours: -10.95 €/MWh
--   Months with the most negative hours: June (141), May (129), April (75)
--   Months with none: NOV, DEC, FEB
--   Hours of the day with the most: 11 to 16, with a peak at 13 (99 hours)
--   Possible explanation: may be linked to high solar output combined with slightly lower demand.
--   Checked: solar averaged 31,077 MWh in negative hours vs. 6,837 in the others;
--      demand 49,513 vs. 53,432 MWh; wind almost the same.
--
-- What this could mean for a factory that can move its load: