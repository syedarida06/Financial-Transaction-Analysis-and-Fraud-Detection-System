-- FINANCIAL TRANSACTION PATTERN ANALYSIS AND FRAUD DETECTION SYSTEM

CREATE DATABASE Financial_Fraud_Analysis;
USE Financial_Fraud_Analysis;

CREATE TABLE Customers (
    customer_id INT PRIMARY KEY,
    customer_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE,
    city VARCHAR(50)
);

CREATE TABLE Accounts (
    account_id INT PRIMARY KEY,
    customer_id INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    account_type VARCHAR(20),
    balance DECIMAL(12,2) NOT NULL DEFAULT 0,
    FOREIGN KEY (customer_id)
        REFERENCES Customers(customer_id)
);

CREATE TABLE Bank_Transactions (
    transaction_id INT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_type ENUM('DEPOSIT','WITHDRAWAL'),
    amount DECIMAL(12,2) NOT NULL,
    transaction_date DATETIME NOT NULL,
    FOREIGN KEY (account_id)
        REFERENCES Accounts(account_id)
);

CREATE TABLE Transfers (
    transfer_id INT PRIMARY KEY,
    sender_account_id INT NOT NULL,
    receiver_account_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    transfer_date DATETIME NOT NULL,

    FOREIGN KEY (sender_account_id)
        REFERENCES Accounts(account_id),

    FOREIGN KEY (receiver_account_id)
        REFERENCES Accounts(account_id),

    CHECK (sender_account_id <> receiver_account_id)
);

INSERT INTO Customers VALUES
(1, 'Rahul Sharma', 'rahul@gmail.com', 'Bangalore'),
(2, 'Priya Reddy', 'priya@gmail.com', 'Hyderabad'),
(3, 'Aman Kumar', 'aman@gmail.com', 'Mumbai'),
(4, 'Sneha Rao', 'sneha@gmail.com', 'Chennai'),
(5, 'Kiran Patel', 'kiran@gmail.com', 'Pune'),
(6, 'Ananya Singh', 'ananya@gmail.com', 'Delhi');

INSERT INTO Accounts VALUES
(1001, 1, 'ACC1001', 'SAVINGS', 100000),
(1002, 2, 'ACC1002', 'SAVINGS', 150000),
(1003, 3, 'ACC1003', 'CURRENT', 200000),
(1004, 4, 'ACC1004', 'SAVINGS', 80000),
(1005, 5, 'ACC1005', 'CURRENT', 250000),
(1006, 6, 'ACC1006', 'SAVINGS', 120000);

INSERT INTO Bank_Transactions VALUES
(1, 1001, 'WITHDRAWAL', 5000, '2026-12-04 09:00:00'),
(2, 1001, 'WITHDRAWAL', 3000, '2026-12-04 09:02:00'),
(3, 1001, 'DEPOSIT', 10000, '2026-12-04 09:05:00'),
(4, 1001, 'WITHDRAWAL', 2000, '2026-12-04 09:10:00'),
(5, 1001, 'DEPOSIT', 15000, '2026-12-04 09:15:00'),
(6, 1001, 'WITHDRAWAL', 4000, '2026-12-04 09:20:00'),

(7, 1002, 'DEPOSIT', 60000, '2026-12-04 10:00:00'),
(8, 1002, 'WITHDRAWAL', 10000, '2026-12-04 10:03:00'),
(9, 1002, 'WITHDRAWAL', 12000, '2026-12-04 10:06:00'),

(10, 1003, 'DEPOSIT', 80000, '2026-12-04 11:00:00'),
(11, 1003, 'WITHDRAWAL', 5000, '2026-12-04 12:00:00'),

(12, 1004, 'DEPOSIT', 20000, '2026-12-05 09:00:00'),
(13, 1004, 'WITHDRAWAL', 3000, '2026-12-05 10:00:00'),

(14, 1005, 'DEPOSIT', 90000, '2026-12-05 11:00:00'),
(15, 1006, 'WITHDRAWAL', 2000, '2026-12-05 12:00:00');

INSERT INTO Transfers VALUES
(1, 1001, 1002, 10000, '2026-12-04 13:00:00'),
(2, 1002, 1003, 75000, '2026-12-04 14:00:00'),
(3, 1003, 1004, 15000, '2026-12-04 15:00:00'),
(4, 1005, 1006, 90000, '2026-12-05 10:00:00'),
(5, 1004, 1001, 5000, '2026-12-05 11:00:00');

SELECT * FROM Customers;
SELECT * FROM Accounts;
SELECT * FROM Bank_Transactions;
SELECT * FROM Transfers;

-- Display customers with their account details
SELECT
    c.customer_name,
    a.account_number,
    a.account_type,
    a.balance
FROM Customers c
INNER JOIN Accounts a
ON c.customer_id = a.customer_id;

-- Find customers having balance greater than 100000
SELECT
    c.customer_name,
    a.balance
FROM Customers c
JOIN Accounts a
ON c.customer_id = a.customer_id
WHERE a.balance > 100000;

-- Find transactions above Rs. 50000
SELECT *
FROM Bank_Transactions
WHERE amount >= 50000;

-- Find total transactions for each account
SELECT
    account_id,
    COUNT(*) AS total_transactions
FROM Bank_Transactions
GROUP BY account_id;

-- Find total transaction amount for each account
SELECT
    account_id,
    SUM(amount) AS total_amount
FROM Bank_Transactions
GROUP BY account_id;

-- Find accounts having more than 3 transactions
SELECT
    account_id,
    COUNT(*) AS transaction_count
FROM Bank_Transactions
GROUP BY account_id
HAVING COUNT(*) > 3;

-- LARGE TRANSACTION DETECTION
SELECT
    t.transaction_id,
    c.customer_name,
    t.account_id,
    t.amount,
    t.transaction_date
FROM Bank_Transactions t
JOIN Accounts a
ON t.account_id = a.account_id
JOIN Customers c
ON a.customer_id = c.customer_id
WHERE t.amount >= 50000;

-- REPEATED TRANSACTION DETECTION
-- Find transactions from the same account
-- occurring within 10 minutes of each other.
SELECT
    t1.account_id,
    t1.transaction_id AS first_transaction,
    t2.transaction_id AS second_transaction,
    t1.amount AS first_amount,
    t2.amount AS second_amount,
    t1.transaction_date AS first_time,
    t2.transaction_date AS second_time
FROM Bank_Transactions t1
JOIN Bank_Transactions t2
ON t1.account_id = t2.account_id
AND t1.transaction_id < t2.transaction_id
WHERE ABS(
    TIMESTAMPDIFF(
        SECOND,
        t1.transaction_date,
        t2.transaction_date
    )
) <= 600;

-- HIGH TRANSACTION FREQUENCY DETECTION
-- Find accounts making 5 or more transactions
-- on the same day
SELECT
    account_id,
    DATE(transaction_date) AS transaction_day,
    COUNT(*) AS total_transactions
FROM Bank_Transactions
GROUP BY account_id, DATE(transaction_date)
HAVING COUNT(*) >= 5;

-- TRANSFER ANALYSIS
-- Display sender and receiver account details
SELECT
    t.transfer_id,
    t.sender_account_id,
    c1.customer_name AS sender_name,
    t.receiver_account_id,
    c2.customer_name AS receiver_name,
    t.amount,
    t.transfer_date
FROM Transfers t
JOIN Accounts a1
ON t.sender_account_id = a1.account_id
JOIN Customers c1
ON a1.customer_id = c1.customer_id
JOIN Accounts a2
ON t.receiver_account_id = a2.account_id
JOIN Customers c2
ON a2.customer_id = c2.customer_id;

-- Find large transfers
SELECT *
FROM Transfers
WHERE amount >= 50000;

-- Find transactions greater than average
-- transaction amount.
SELECT *
FROM Bank_Transactions
WHERE amount > (
    SELECT AVG(amount)
    FROM Bank_Transactions
);

-- Classify transactions based on their amount.
SELECT
    transaction_id,
    account_id,
    amount,
    CASE
        WHEN amount >= 50000 THEN 'HIGH AMOUNT'
        WHEN amount >= 20000 THEN 'MEDIUM AMOUNT'
        ELSE 'NORMAL AMOUNT'
    END AS transaction_category
FROM Bank_Transactions;

-- SUSPICIOUS ACTIVITY VIEW
CREATE VIEW Suspicious_Activity_Report AS

-- Large transactions
SELECT
    'TRANSACTION' AS activity_type,
    transaction_id AS activity_id,
    account_id,
    amount,
    transaction_date AS activity_date,
    'Large transaction' AS reason
FROM Bank_Transactions
WHERE amount >= 50000

UNION ALL

-- Repeated transactions within 10 minutes
SELECT
    'TRANSACTION',
    t1.transaction_id,
    t1.account_id,
    t1.amount,
    t1.transaction_date,
    'Repeated transaction'
FROM Bank_Transactions t1
WHERE EXISTS (
    SELECT 1
    FROM Bank_Transactions t2
    WHERE t1.account_id = t2.account_id
    AND t1.transaction_id <> t2.transaction_id
    AND ABS(
        TIMESTAMPDIFF(
            SECOND,
            t1.transaction_date,
            t2.transaction_date
        )
    ) <= 600
)

UNION ALL

-- High transaction frequency
SELECT
    'TRANSACTION',
    t.transaction_id,
    t.account_id,
    t.amount,
    t.transaction_date,
    'High transaction frequency'
FROM Bank_Transactions t
WHERE EXISTS (
    SELECT 1
    FROM Bank_Transactions x
    WHERE x.account_id = t.account_id
    AND DATE(x.transaction_date) = DATE(t.transaction_date)
    GROUP BY x.account_id, DATE(x.transaction_date)
    HAVING COUNT(*) >= 5
)

UNION ALL

-- Large money transfers
SELECT
    'TRANSFER',
    transfer_id,
    sender_account_id,
    amount,
    transfer_date,
    'Large money transfer'
FROM Transfers
WHERE amount >= 50000;

-- FINAL SUSPICIOUS ACTIVITY REPORT
SELECT *
FROM Suspicious_Activity_Report
ORDER BY account_id, activity_date;

-- FINAL ACCOUNT SUMMARY
SELECT
    c.customer_name,
    a.account_id,
    a.balance,
    COUNT(t.transaction_id) AS total_transactions,
    COALESCE(SUM(t.amount), 0) AS total_transaction_amount
FROM Customers c
JOIN Accounts a
ON c.customer_id = a.customer_id
LEFT JOIN Bank_Transactions t
ON a.account_id = t.account_id
GROUP BY
    c.customer_name,
    a.account_id,
    a.balance
ORDER BY total_transaction_amount DESC;
