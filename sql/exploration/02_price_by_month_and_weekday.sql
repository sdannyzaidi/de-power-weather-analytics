-- Question: how do prices change by month and between weekdays and weekends?

-- Question: how do prices change by month?
SELECT
    EXTRACT(MONTH FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') AS berlin_month,
    COUNT(*) AS record_count,
    ROUND(AVG(sh.value), 2) AS average_price,
    MIN(sh.value) AS lowest_price,
    MAX(sh.value) AS highest_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY berlin_month
ORDER BY berlin_month;

-- Question: how do prices change between weekdays and weekends?
SELECT
	CASE
		WHEN EXTRACT(ISODOW FROM sh.ts_utc AT TIME ZONE 'Europe/Berlin') IN (6, 7) THEN 'Weekend'
		ELSE 'Weekday'
	END AS day_type,
    COUNT(*) AS record_count,
    ROUND(AVG(sh.value), 2) AS average_price
FROM raw.smard_hourly AS sh
WHERE sh.series_id = 4169
    AND sh.ts_utc >= TIMESTAMPTZ '2025-01-01 00:00:00 Europe/Berlin'
    AND sh.ts_utc < TIMESTAMPTZ '2026-01-01 00:00:00 Europe/Berlin'
GROUP BY day_type
ORDER BY day_type;

-- Question 2: how did day-ahead prices differ by month, and between weekdays and weekends, in 2025?
--
-- Answer, by month:
--   Cheapest month on average: JUNE            (63.99 €/MWh)
--   Most expensive month on average: FEB       (128.52 €/MWh)
--   Month with the lowest single price: MAY    (-250.32 €/MWh)
--   Is that also the cheapest month on average? NO
--   Possible explanation: Mostly likely because the demand for May was lower than June even when the solar production was higher in June
--   Possible explanation: may be linked to lower demand and higher solar output in summer.
--   Checked: June vs. February: demand 48,998 vs. 59,624 MWh, solar 14,633 vs. 4,492 MWh.
--   Lowest price: Sunday 11 May, 13:00, when solar (44,042 MWh) was above demand (40,144 MWh).
--
-- Answer, weekdays vs. weekends:
--   Weekday average:   96.21 €/MWh
--   Weekend average:   72.03 €/MWh
--   Weekends are cheaper by: 24.18 €/MWh (25.13 %)
--   Possible explanation: may be linked to lower demand, as many offices and factories are closed.
--   Checked: demand 46,692 MWh on weekends vs. 55,759 on weekdays; solar almost the same.
--
-- Limitation: public holidays on weekdays are counted as weekdays.