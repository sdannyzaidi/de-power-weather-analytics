-- Question: how do prices differ when wind and solar cover a small or large share of demand?

-- Part A: one row per hour, with price, demand, solar and wind side by side
SELECT
    sh.ts_utc,
    MAX(sh.value) FILTER (WHERE sh.series_id = 4169) AS price,
    MAX(sh.value) FILTER (WHERE sh.series_id = 4068) AS solar,
    MAX(sh.value) FILTER (WHERE sh.series_id = 410) AS demand,
    MAX(sh.value) FILTER (WHERE sh.series_id = 4067) AS wind_onshore,
    MAX(sh.value) FILTER (WHERE sh.series_id = 1225) AS wind_offshore
FROM raw.smard_hourly AS sh
WHERE sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY sh.ts_utc
ORDER BY sh.ts_utc;

-- Part B: average price and negative hours by wind and solar share of demand
WITH market_hours AS (
    SELECT
        sh.ts_utc,
        MAX(sh.value) FILTER (WHERE sh.series_id = 4169) AS price,
        MAX(sh.value) FILTER (WHERE sh.series_id = 4068) AS solar,
        MAX(sh.value) FILTER (WHERE sh.series_id = 410) AS demand,
        MAX(sh.value) FILTER (WHERE sh.series_id = 4067) AS wind_onshore,
        MAX(sh.value) FILTER (WHERE sh.series_id = 1225) AS wind_offshore
    FROM raw.smard_hourly AS sh
    WHERE sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
        AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
    GROUP BY sh.ts_utc
),
market_share AS (
    SELECT
        mh.ts_utc,
        mh.price,
        100.0 * (mh.solar + mh.wind_onshore + mh.wind_offshore) / mh.demand AS wind_solar_share
    FROM market_hours AS mh
)
SELECT
    CASE
        WHEN ms.wind_solar_share < 25 THEN '0-25 %'
        WHEN ms.wind_solar_share < 50 THEN '25-50 %'
        WHEN ms.wind_solar_share < 75 THEN '50-75 %'
        ELSE '75 % or more'
    END AS share_group,
    COUNT(*) AS total_hours,
    ROUND(AVG(ms.price), 2) AS average_price,
    COUNT(*) FILTER (WHERE ms.price < 0) AS negative_hours
FROM market_share AS ms
GROUP BY share_group
ORDER BY share_group;

-- Question 4: how did day-ahead prices differ by wind and solar share of demand in 2025?
--
-- Answer:
--   Average price by share of demand covered by wind and solar:
--     0-25 %:         132.07 €/MWh   (2,475 hours)
--     25-50 %:        103.19 €/MWh   (2,923 hours)
--     50-75 %:         70.62 €/MWh   (2,012 hours)
--     75 % or more:     8.80 €/MWh   (1,350 hours)
--   A higher wind and solar share was associated with lower prices: the average was
--      123.27 €/MWh lower in the highest group than in the lowest.
--   Negative hours: 558 of 573 were in the group with 75 % or more; the other 15 were in 50-75 %.
--   Limits: this does not show that wind and solar alone cause low prices. Demand is part of
--      the share, and other factors, such as fuel prices and imports, are not included.
--      Wind and solar are also not all renewables.
