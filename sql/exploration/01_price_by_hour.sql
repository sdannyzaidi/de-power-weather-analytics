-- Question: which hours of the day had the lowest average price in 2025?
SELECT
    EXTRACT(HOUR FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') AS berlin_hour,
    COUNT(*) AS record_count,
    ROUND(AVG(sh.value), 2) AS average_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY berlin_hour
ORDER BY average_price;

-- Question: which hours of the day had the lowest average price in 2025?
-- Answer:
--   Cheapest hours: the cheapest hours of the day were around midday from 11 hour till 14 hour
--   Most expensive hours: the most expensive hours were from evening into the night from 18 hour till 21 hour
--   Gap between the cheapest and most expensive hour: 90,19 €/MWh
--   Possible explanation: could be linked to solar output, which is highest around midday
--      and almost zero by 19:00, while average demand is similar at both times.
