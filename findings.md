# Findings - Trading Activity Exploration

## Table Overview
- Table: `trading_activity`
- Total rows: 5,000
- Grain: one row per trade (each row = one buy + sell transaction)
- Total columns: 15

## Data Quality
- No NULL values in any column.
- No placeholder/"n/a"-style strings detected in categorical columns.

## Dimensions vs. Measures

**Dimensions** (used to slice/group the data):
- `trade_id` - unique trade identifier
- `trade_date` - date of trade
- `client_id` - client identifier (500 distinct clients across 5,000 trades; clients place multiple trades)
- `client_segment` - Retail, HNI, Institutional
- `region` - North, South, East, West
- `sector` - Banking, Pharma, Tech, Energy, Auto, FMCG
- `asset_type` - Equity, ETF, Bond, Commodity
- `trade_channel` - Mobile, Web, Branch
- `is_intraday` - boolean flag (intraday vs. non-intraday trade)
- `trader_experience_years` - attribute of the trader; used for bucketing/slicing rather than as an outcome measure

**Measures** (values being measured/aggregated):
- `quantity`
- `buy_price`
- `sell_price`
- `brokerage_percent`
- `transaction_tax`

## Distinct Value Counts by Dimension

| Dimension | Total Trades by Category |
|---|---|
| **client_segment** | Retail: 1,666 · HNI: 1,678 · Institutional: 1,656 |
| **region** | North: 1,243 · East: 1,207 · South: 1,287 · West: 1,263 |
| **sector** | Energy: 805 · Pharma: 838 · FMCG: 841 · Tech: 822 · Banking: 822 · Auto: 872 |
| **asset_type** | Bond: 1,269 · Commodity: 1,250 · Equity: 1,196 · ETF: 1,285 |
| **trade_channel** | Mobile: 1,699 · Web: 1,655 · Branch: 1,646 |
| **is_intraday** | False: 1,974 · True: 3,026 |

All categorical dimensions are near-evenly distributed across their respective categories, consistent with random/uniform assignment.

## Client / Segment Relationship
- 500 distinct `client_id` values across 5,000 trades — clients place multiple trades.
- No fixed relationship between `client_id` and `client_segment`: the same client can appear under more than one segment across different trades (segment is assigned per trade, not as a stable client attribute).

## Date Range
- Earliest trade date: 2025-06-30
- Latest trade date: 2026-06-29
- Range: approximately 365 days (1 year)

## Row-Level Gross Profitability (price direction only, no costs factored in)
- Computed a `trade_outcome` flag per trade comparing `sell_price` to `buy_price` directly (Profitable / Loss / Break-even).
- This is a diagnostic, row-level check only — it ignores `quantity`, `brokerage_percent`, and `transaction_tax`, and was superseded by the net P&L measure used in analysis.