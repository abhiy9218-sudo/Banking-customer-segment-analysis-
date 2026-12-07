DROP TABLE IF EXISTS banking_transactions;
-- creating table 
CREATE TABLE banking_transactions (
    transaction_id VARCHAR(20) PRIMARY KEY,
    customer_id VARCHAR(20) NOT NULL,
    transaction_date DATE,
    transaction_time TIME,
    account_type VARCHAR(50),
    transaction_type VARCHAR(50),
    transaction_amount NUMERIC(15,2),
    transaction_direction VARCHAR(10),
    account_balance NUMERIC(15,2),
    merchant_category VARCHAR(100),
    state VARCHAR(50),
    credit_score INTEGER,
    has_loan INTEGER,
    loan_type VARCHAR(50),
    emi_amount NUMERIC(15,2),
    transaction_status VARCHAR(20),
    channel VARCHAR(50),
    kyc_status VARCHAR(20),
    is_fraud INTEGER,
    transaction_hour INTEGER
);

select * from banking_transactions;

COPY banking_transactions(
     transaction_id,
	 customer_id,
	 transaction_date,
	 transaction_time,
	 account_type, 
	 transaction_amount, 
	 transaction_direction,
	 account_balance,
	 merchant_category,
	 state,
	 credit_score,
	 has_loan,
	 loan_type,
	 emi_amount,
	 transaction_status,
	 channel,
	 kyc_status,
	 is_fraud,
	 transaction_hour
)
FROM 'C:\Project_Dataset\indian_banking_transactions.csv'
DELIMITER ','
CSV HEADER;

-- loading dataset 
copy banking_transactions
FROM 'C:\Project_Dataset\indian_banking_transactions.csv'
WITH (
    FORMAT CSV,
    HEADER TRUE,
    DELIMITER ',',
    ENCODING 'UTF8'
);

-- verifying the dataset 
SELECT COUNT(*) AS total_rows
FROM banking_transactions;

SELECT *
FROM banking_transactions
LIMIT 10;

-- checking the missing values
SELECT
    COUNT(*) AS total_rows,

    COUNT(*) FILTER (
        WHERE transaction_id IS NULL
    ) AS missing_transaction_id,

    COUNT(*) FILTER (
        WHERE customer_id IS NULL
    ) AS missing_customer_id,

    COUNT(*) FILTER (
        WHERE transaction_date IS NULL
    ) AS missing_transaction_date,

    COUNT(*) FILTER (
        WHERE transaction_amount IS NULL
    ) AS missing_transaction_amount,

    COUNT(*) FILTER (
        WHERE account_balance IS NULL
    ) AS missing_account_balance,

    COUNT(*) FILTER (
        WHERE credit_score IS NULL
    ) AS missing_credit_score,

    COUNT(*) FILTER (
        WHERE loan_type IS NULL
    ) AS missing_loan_type
FROM banking_transactions;

-- checking the duplicate transactions 
SELECT
    transaction_id,
    COUNT(*) AS duplicate_count
FROM banking_transactions
GROUP BY transaction_id
HAVING COUNT(*) > 1;

-- invalid values 
SELECT *
FROM banking_transactions
WHERE transaction_amount < 0
   OR account_balance < 0
   OR credit_score NOT BETWEEN 300 AND 900
   OR has_loan NOT IN (0, 1)
   OR is_fraud NOT IN (0, 1)
   OR transaction_hour NOT BETWEEN 0 AND 23;

-- creating indexes 
CREATE INDEX idx_banking_customer
ON banking_transactions(customer_id);

CREATE INDEX idx_banking_date
ON banking_transactions(transaction_date);

CREATE INDEX idx_banking_status
ON banking_transactions(transaction_status);

CREATE INDEX idx_banking_state
ON banking_transactions(state);

CREATE INDEX idx_banking_fraud
ON banking_transactions(is_fraud);

-- Basic kpis 
SELECT
    COUNT(*) AS total_customers,
    ROUND(AVG(average_balance), 2) AS average_customer_balance,
    ROUND(AVG(average_credit_score), 2) AS average_credit_score,
    ROUND(AVG(total_transaction_amount), 2)
        AS average_customer_transaction_value,
    SUM(total_transactions) AS total_transactions,
    COUNT(*) FILTER (WHERE has_loan = 1) AS customers_with_loan
FROM banking_transactions;
	

