/*
===============================================================================
Trading Activity - Risk-Return Analysis
===============================================================================
Purpose:
    - To compute net P&L (after brokerage and transaction tax) per trade.
    - To test whether risk-return profile (win rate, average net P&L, and
      P&L volatility) differs across client segment, sector, asset type,
      region, or trade type (intraday vs. non-intraday).
    - To characterize the shape of trade-level risk independent of any
      segmenting dimension.

Business Question:
    Does risk-return profile differ meaningfully across client segment,
    sector, asset type, region, or trade type? Where does risk actually
    show up in this dataset?

Key Measure:
    net_pnl = ((sell_price - buy_price) * quantity)
              - (brokerage_percent/100 * (buy_price + sell_price) * quantity)
              - transaction_tax

    Assumption: brokerage_percent is applied to total transaction value
    across both buy and sell legs (not a flat fee, not single-leg only).
    This is a stated assumption, not derived from the schema -- see insights.md.

Table Used:
    - trading_activity
===============================================================================
*/

-- Row-level net profitability (P&L after brokerage and tax)
SELECT 
    trade_id,
    trade_date,
    client_id,
    quantity,
    buy_price,
    sell_price,
    brokerage_percent,
    transaction_tax,
    ROUND(
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax
    , 2) AS net_pnl,
    CASE 
        WHEN ((sell_price - buy_price) * quantity)
             - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
             - transaction_tax > 0 THEN 'Profitable'
        WHEN ((sell_price - buy_price) * quantity)
             - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
             - transaction_tax < 0 THEN 'Loss'
        ELSE 'Break-even'
    END AS net_outcome
FROM trading_activity
ORDER BY trade_id;

-- Win rate + avg net P&L + volatility (risk), by client_segment
WITH trade_pnl AS (
    SELECT
        client_segment,
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax AS net_pnl
    FROM trading_activity
)
SELECT 
    client_segment,
    COUNT(*) AS total_trades,
    ROUND(100.0 * SUM(CASE WHEN net_pnl > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS win_rate_pct,
    ROUND(AVG(net_pnl), 2) AS avg_net_pnl,
    ROUND(STDDEV(net_pnl), 2) AS pnl_stddev,
    ROUND(MIN(net_pnl), 2) AS worst_trade,
    ROUND(MAX(net_pnl), 2) AS best_trade
FROM trade_pnl
GROUP BY client_segment
ORDER BY client_segment;

-- Same breakdown, by sector
WITH trade_pnl AS (
    SELECT
        sector,
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax AS net_pnl
    FROM trading_activity
)
SELECT 
    sector,
    COUNT(*) AS total_trades,
    ROUND(100.0 * SUM(CASE WHEN net_pnl > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS win_rate_pct,
    ROUND(AVG(net_pnl), 2) AS avg_net_pnl,
    ROUND(STDDEV(net_pnl), 2) AS pnl_stddev,
    ROUND(MIN(net_pnl), 2) AS worst_trade,
    ROUND(MAX(net_pnl), 2) AS best_trade
FROM trade_pnl
GROUP BY sector
ORDER BY sector;

-- Same breakdown, by asset_type
WITH trade_pnl AS (
    SELECT
        asset_type,
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax AS net_pnl
    FROM trading_activity
)
SELECT 
    asset_type,
    COUNT(*) AS total_trades,
    ROUND(100.0 * SUM(CASE WHEN net_pnl > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS win_rate_pct,
    ROUND(AVG(net_pnl), 2) AS avg_net_pnl,
    ROUND(STDDEV(net_pnl), 2) AS pnl_stddev,
    ROUND(MIN(net_pnl), 2) AS worst_trade,
    ROUND(MAX(net_pnl), 2) AS best_trade
FROM trade_pnl
GROUP BY asset_type
ORDER BY asset_type;

-- Same breakdown, by region
WITH trade_pnl AS (
    SELECT
        region,
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax AS net_pnl
    FROM trading_activity
)
SELECT 
    region,
    COUNT(*) AS total_trades,
    ROUND(100.0 * SUM(CASE WHEN net_pnl > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS win_rate_pct,
    ROUND(AVG(net_pnl), 2) AS avg_net_pnl,
    ROUND(STDDEV(net_pnl), 2) AS pnl_stddev,
    ROUND(MIN(net_pnl), 2) AS worst_trade,
    ROUND(MAX(net_pnl), 2) AS best_trade
FROM trade_pnl
GROUP BY region
ORDER BY region;

-- Same breakdown, by is_intraday
WITH trade_pnl AS (
    SELECT
        is_intraday,
        ((sell_price - buy_price) * quantity)
        - ((brokerage_percent / 100.0) * (buy_price + sell_price) * quantity)
        - transaction_tax AS net_pnl
    FROM trading_activity
)
SELECT 
    is_intraday,
    COUNT(*) AS total_trades,
    ROUND(100.0 * SUM(CASE WHEN net_pnl > 0 THEN 1 ELSE 0 END) / COUNT(*), 2) AS win_rate_pct,
    ROUND(AVG(net_pnl), 2) AS avg_net_pnl,
    ROUND(STDDEV(net_pnl), 2) AS pnl_stddev,
    ROUND(MIN(net_pnl), 2) AS worst_trade,
    ROUND(MAX(net_pnl), 2) AS best_trade
FROM trade_pnl
GROUP BY is_intraday
ORDER BY is_intraday;