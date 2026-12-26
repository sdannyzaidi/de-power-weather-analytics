-- Question 5: how much could a factory have saved in 2025 by moving load to the 4 cheapest hours of each day?
WITH ranked_hours AS (
    SELECT
        (sh.ts_utc AT TIME ZONE 'Europe/Berlin')::date AS berlin_day,
        EXTRACT(HOUR FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') AS berlin_hour,
        sh.value AS price,
        ROW_NUMBER() OVER (
            PARTITION BY (sh.ts_utc AT TIME ZONE 'Europe/Berlin')::date
            ORDER BY sh.value, sh.ts_utc
        ) AS price_rank
    FROM raw.smard_hourly AS sh
    WHERE sh.series_id = 4169
        AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
        AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
),
daily_prices AS (
    SELECT
        rh.berlin_day,
        AVG(rh.price) FILTER (WHERE rh.price_rank <= 4) AS cheapest_4h_price,
        AVG(rh.price) AS daily_average_price,
        AVG(rh.price) - AVG(rh.price) FILTER (WHERE rh.price_rank <= 4) AS price_gap
    FROM ranked_hours AS rh
    GROUP BY rh.berlin_day
)
SELECT
    COUNT(*) AS total_days,
    ROUND(AVG(dp.cheapest_4h_price), 2) AS average_cheapest_4h_price,
    ROUND(AVG(dp.daily_average_price), 2) AS average_daily_price,
    ROUND(AVG(dp.price_gap), 2) AS average_gap,
    ROUND(SUM(dp.price_gap), 2) AS yearly_savings_eur
FROM daily_prices AS dp;


-- Answer:
--   Shifting 1,000 kWh (1 MWh) a day would have saved about 17,878 € in 2025.
--   Average price of the 4 cheapest hours:    40.34 €/MWh
--   Average price over the whole day:         89.32 €/MWh
--   Average gap:                              48.98 €/MWh (about 55 % lower)