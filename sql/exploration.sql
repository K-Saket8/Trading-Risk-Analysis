/*
===============================================================================
Trading Activity - Exploratory Data Analysis
===============================================================================
Purpose:
    - To explore the structure, grain, and quality of the trading_activity table.
    - To understand the distinct values and distribution across all categorical
      dimensions before formulating business questions.
    - To do an initial row-level check of gross profitability (price direction
      only) as a precursor to the net profitability measure used in analysis.

Table Used:
    - trading_activity
===============================================================================
*/

-- Preview the full table
SELECT * FROM trading_activity;

-- Total row count
SELECT COUNT(*) FROM trading_activity;

-- Null check on a key column
SELECT * FROM trading_activity WHERE client_id IS NULL;

-- Null check across the full row (defensive check)
SELECT * 
FROM trading_activity t 
WHERE NOT (t IS NOT NULL);

-- Distinct client count vs total trades (confirms clients trade multiple times)
SELECT COUNT(DISTINCT client_id) FROM trading_activity;

-- Distinct values per categorical dimension
SELECT DISTINCT client_segment FROM trading_activity;
SELECT DISTINCT region FROM trading_activity;
SELECT DISTINCT sector FROM trading_activity;
SELECT DISTINCT asset_type FROM trading_activity;
SELECT DISTINCT trade_channel FROM trading_activity;

-- Row counts per client_segment, with distinct client overlap check
SELECT 
    client_segment,
    COUNT(*) AS totaltrades,
    COUNT(DISTINCT client_id) AS totalclients
FROM trading_activity 
GROUP BY client_segment;

-- Row counts per other categorical dimensions
SELECT region, COUNT(*) FROM trading_activity GROUP BY region;
SELECT sector, COUNT(*) FROM trading_activity GROUP BY sector;
SELECT trade_channel, COUNT(*) FROM trading_activity GROUP BY trade_channel;
SELECT is_intraday, COUNT(*) FROM trading_activity GROUP BY is_intraday;

-- Date range of trades
SELECT MIN(trade_date) AS oldestdate, MAX(trade_date) AS newestdate 
FROM trading_activity;

-- Row-level gross profitability check (price direction only, no costs factored in)
-- This is a diagnostic step only -- superseded by the net profitability measure
-- used in the analysis phase.
SELECT
    trade_id,
    trade_date,
    client_id,
    sell_price,
    buy_price,
    CASE 
        WHEN sell_price > buy_price THEN 'Profitable'
        WHEN sell_price < buy_price THEN 'Loss'
        ELSE 'Break-even'
    END AS trade_outcome
FROM trading_activity
ORDER BY trade_id;