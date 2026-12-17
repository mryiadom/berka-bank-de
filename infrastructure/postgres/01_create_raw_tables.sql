CREATE TABLE IF NOT EXISTS raw.district (
    A1 INTEGER PRIMARY KEY,
    A2 TEXT,
    A3 TEXT,
    A4 INTEGER,
    A5 INTEGER,
    A6 INTEGER,
    A7 INTEGER,
    A8 INTEGER,
    A9 INTEGER,
    A10 FLOAT,
    A11 INTEGER,
    A12 TEXT,
    A13 FLOAT,
    A14 INTEGER,
    A15 TEXT,
    A16 INTEGER
);

CREATE TABLE IF NOT EXISTS raw.account (
    account_id INTEGER PRIMARY KEY,
    district_id INTEGER NOT NULL REFERENCES raw.district (A1),
    frequency TEXT NOT NULL,
    date INTEGER NOT NULL
);

CREATE TABLE IF NOT EXISTS raw.client (
    client_id INTEGER PRIMARY KEY,
    birth_number INTEGER NOT NULL,
    district_id INTEGER NOT NULL REFERENCES raw.district (A1)
);

CREATE TABLE IF NOT EXISTS raw.disp (
    disp_id INTEGER PRIMARY KEY,
    client_id INTEGER NOT NULL REFERENCES raw.client (client_id),
    account_id INTEGER NOT NULL REFERENCES raw.account (account_id),
    type TEXT NOT NULL
);

CREATE TABLE IF NOT EXISTS raw.card (
    card_id INTEGER PRIMARY KEY,
    disp_id INTEGER NOT NULL REFERENCES raw.disp (disp_id),
    type TEXT NOT NULL,
    issued TEXT NOT NULL            -- 'YYMMDD 00:00:00' in the source
);

CREATE TABLE IF NOT EXISTS raw.loan (
    loan_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES raw.account (account_id),
    date INTEGER NOT NULL,
    amount INTEGER NOT NULL,
    duration INTEGER NOT NULL,
    payments NUMERIC NOT NULL,
    status TEXT NOT NULL
);

-- "order" is a reserved word, so the table is permanent_order
CREATE TABLE IF NOT EXISTS raw.permanent_order (
    order_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES raw.account (account_id),
    bank_to TEXT NOT NULL,
    account_to INTEGER NOT NULL,
    amount NUMERIC NOT NULL,
    k_symbol TEXT
);

CREATE TABLE IF NOT EXISTS raw.trans (
    trans_id INTEGER PRIMARY KEY,
    account_id INTEGER NOT NULL REFERENCES raw.account (account_id),
    date INTEGER NOT NULL,
    type TEXT NOT NULL,
    operation TEXT,                 -- blank on some rows
    amount NUMERIC NOT NULL,
    balance NUMERIC NOT NULL,
    k_symbol TEXT,                  -- blank on some rows
    bank TEXT,                      -- blank when there is no partner
    account INTEGER                 -- blank loads as NULL
);
