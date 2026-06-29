DROP TABLE IF EXISTS trading_activity;

CREATE TABLE trading_activity (
    trade_id SERIAL PRIMARY KEY,

    trade_date DATE NOT NULL,

    client_id INT NOT NULL,

    client_segment VARCHAR(20) NOT NULL
        CHECK (client_segment IN ('Retail', 'HNI', 'Institutional')),

    region VARCHAR(30) NOT NULL
        CHECK (region IN ('North', 'South', 'East', 'West')),

    sector VARCHAR(30) NOT NULL
        CHECK (sector IN ('Banking', 'Pharma', 'Tech', 'Energy', 'Auto', 'FMCG')),

    asset_type VARCHAR(20) NOT NULL
        CHECK (asset_type IN ('Equity', 'ETF', 'Bond', 'Commodity')),

    quantity INT NOT NULL
        CHECK (quantity > 0),

    buy_price NUMERIC(10,2) NOT NULL
        CHECK (buy_price > 0),

    sell_price NUMERIC(10,2) NOT NULL
        CHECK (sell_price > 0),

    brokerage_percent NUMERIC(5,2) NOT NULL
        CHECK (brokerage_percent >= 0),

    transaction_tax NUMERIC(10,2) NOT NULL
        CHECK (transaction_tax >= 0),

    trader_experience_years INT NOT NULL
        CHECK (trader_experience_years >= 0),

    trade_channel VARCHAR(20) NOT NULL
        CHECK (trade_channel IN ('Mobile', 'Web', 'Branch')),

    is_intraday BOOLEAN NOT NULL
);


INSERT INTO trading_activity (
    trade_date,
    client_id,
    client_segment,
    region,
    sector,
    asset_type,
    quantity,
    buy_price,
    sell_price,
    brokerage_percent,
    transaction_tax,
    trader_experience_years,
    trade_channel,
    is_intraday
)
SELECT
    CURRENT_DATE - FLOOR(random() * 365)::INT,

    FLOOR(random() * 500 + 1)::INT,

    segments[1 + FLOOR(random() * array_length(segments, 1))::INT],

    regions[1 + FLOOR(random() * array_length(regions, 1))::INT],

    sectors[1 + FLOOR(random() * array_length(sectors, 1))::INT],

    assets[1 + FLOOR(random() * array_length(assets, 1))::INT],

    FLOOR(random() * 900 + 100)::INT,

    buy_price,

    ROUND(
        (
            buy_price *
            (
                1 +
                CASE
                    WHEN random() < 0.15
                        THEN -(random() * 0.15)      -- losses up to 15%
                    ELSE (random() * 0.25)          -- gains up to 25%
                END
            )
        )::NUMERIC,
        2
    ),

    ROUND((0.10 + random() * 1.40)::NUMERIC, 2),

    ROUND((50 + random() * 450)::NUMERIC, 2),

    FLOOR(random() * 16)::INT,

    channels[1 + FLOOR(random() * array_length(channels, 1))::INT],

    random() < 0.60

FROM (
    SELECT
        ROUND((500 + random() * 4500)::NUMERIC, 2) AS buy_price,

        ARRAY['Retail', 'HNI', 'Institutional'] AS segments,
        ARRAY['North', 'South', 'East', 'West'] AS regions,
        ARRAY['Banking', 'Pharma', 'Tech', 'Energy', 'Auto', 'FMCG'] AS sectors,
        ARRAY['Equity', 'ETF', 'Bond', 'Commodity'] AS assets,
        ARRAY['Mobile', 'Web', 'Branch'] AS channels

    FROM generate_series(1, 5000)
) t;

