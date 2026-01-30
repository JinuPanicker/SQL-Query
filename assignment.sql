-- Creating Database
CREATE DATABASE banking_system; 
USE banking_system;


-- -----------------------------------------------------------------------------------
-- Creating Tables
-- Master Tables
CREATE TABLE Branch (
    branch_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    state VARCHAR(50) NOT NULL,
    contact_number VARCHAR(15) UNIQUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Account_Type (
    account_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    interest_rate DECIMAL(5,2) CHECK (interest_rate >= 0),
    minimum_balance DECIMAL(12,2) DEFAULT 0 CHECK (minimum_balance >= 0)
);

CREATE TABLE Transaction_Type (
    transaction_type_id INT AUTO_INCREMENT PRIMARY KEY,
    type_name VARCHAR(50) NOT NULL UNIQUE,
    transaction_fee DECIMAL(10,2) DEFAULT 0 CHECK (transaction_fee >= 0)
);

CREATE TABLE Loan_Type (
    loan_type_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_name VARCHAR(50) NOT NULL UNIQUE,
    interest_rate DECIMAL(5,2) CHECK (interest_rate > 0),
    max_amount DECIMAL(15,2) CHECK (max_amount > 0)
);

CREATE TABLE Card_Type (
    card_type_id INT AUTO_INCREMENT PRIMARY KEY,
    card_name VARCHAR(50) NOT NULL UNIQUE,
    annual_fee DECIMAL(10,2) DEFAULT 0 CHECK (annual_fee >= 0)
);

CREATE TABLE Service (
    service_id INT AUTO_INCREMENT PRIMARY KEY,
    service_name VARCHAR(100) NOT NULL UNIQUE,
    service_description VARCHAR(255)
);

-- Core Entity Tables
CREATE TABLE Customer (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    phone VARCHAR(15) UNIQUE,
    date_of_birth DATE NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE Employee (
    employee_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    first_name VARCHAR(50) NOT NULL,
    last_name VARCHAR(50) NOT NULL,
    role VARCHAR(50),
    hire_date DATE NOT NULL,
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id)
);

CREATE TABLE Account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    branch_id INT NOT NULL,
    account_type_id INT NOT NULL,
    account_number VARCHAR(20) UNIQUE NOT NULL,
    balance DECIMAL(15,2) DEFAULT 0 CHECK (balance >= 0),
    status ENUM('ACTIVE','CLOSED','SUSPENDED') DEFAULT 'ACTIVE',
    opened_date DATE NOT NULL,
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id),
    FOREIGN KEY (account_type_id) REFERENCES Account_Type(account_type_id)
);


CREATE TABLE Transaction (
    transaction_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    transaction_type_id INT NOT NULL,
    amount DECIMAL(15,2) NOT NULL CHECK (amount > 0),
    transaction_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (account_id) REFERENCES Account(account_id),
    FOREIGN KEY (transaction_type_id) REFERENCES Transaction_Type(transaction_type_id)
);

CREATE TABLE Loan (
    loan_id INT AUTO_INCREMENT PRIMARY KEY,
    loan_type_id INT NOT NULL,
    loan_amount DECIMAL(15,2) NOT NULL CHECK (loan_amount > 0),
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status ENUM('ACTIVE','CLOSED','DEFAULTED') DEFAULT 'ACTIVE',
    FOREIGN KEY (loan_type_id) REFERENCES Loan_Type(loan_type_id)
);

CREATE TABLE Card (
    card_id INT AUTO_INCREMENT PRIMARY KEY,
    card_type_id INT NOT NULL,
    card_number VARCHAR(20) UNIQUE NOT NULL,
    account_id INT NOT NULL,
    expiry_date DATE NOT NULL,
    status ENUM('ACTIVE','BLOCKED','EXPIRED') DEFAULT 'ACTIVE',
    FOREIGN KEY (card_type_id) REFERENCES Card_Type(card_type_id),
    FOREIGN KEY (account_id) REFERENCES Account(account_id)
);


-- Junction Tables
-- Customer <-> Account
CREATE TABLE Customer_Account (
    customer_id INT NOT NULL,
    account_id INT NOT NULL,
    ownership_type ENUM('PRIMARY','JOINT') DEFAULT 'PRIMARY',
    PRIMARY KEY (customer_id, account_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (account_id) REFERENCES Account(account_id)
);


-- Customer <-> Branch
CREATE TABLE Customer_Branch (
    customer_id INT NOT NULL,
    branch_id INT NOT NULL,
    PRIMARY KEY (customer_id, branch_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (branch_id) REFERENCES Branch(branch_id)
);

-- Customer <-> Loan
CREATE TABLE Customer_Loan (
    customer_id INT NOT NULL,
    loan_id INT NOT NULL,
    PRIMARY KEY (customer_id, loan_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (loan_id) REFERENCES Loan(loan_id)
);

-- Customer <-> Service
CREATE TABLE Customer_Service (
    customer_id INT NOT NULL,
    service_id INT NOT NULL,
    subscription_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (customer_id, service_id),
    FOREIGN KEY (customer_id) REFERENCES Customer(customer_id),
    FOREIGN KEY (service_id) REFERENCES Service(service_id)
);



-- -------------------------------------------------------------------------------------
-- Inserting Data

INSERT INTO Branch (branch_name, city, state, contact_number) VALUES
('Central Branch', 'Delhi', 'Delhi', '2125551001'),
('North Branch', 'Kolkata', 'West Bengal', '3125552002'),
('West Branch', 'Mumbai', 'Maharashtra', '2135553003'),
('South Branch', 'Bengaluru', 'Karnataka', '6175554004'),
('East Branch', 'Surat', 'Gujarat', '7135555005');

INSERT INTO Account_Type (type_name, interest_rate, minimum_balance) VALUES
('Savings', 3.50, 500.00),
('Checking', 0.00, 0.00),
('Fixed Deposit', 6.75, 10000.00),
('Student Savings', 2.25, 100.00),
('Business Checking', 0.00, 5000.00);

INSERT INTO Transaction_Type (type_name, transaction_fee) VALUES
('Deposit', 0.00),
('Withdrawal', 1.50),
('Transfer', 2.00),
('Bill Payment', 1.00),
('Interest Credit', 0.00);

INSERT INTO Loan_Type (loan_name, interest_rate, max_amount) VALUES
('Home Loan', 7.25, 5000000.00),
('Personal Loan', 11.50, 500000.00),
('Car Loan', 8.90, 1500000.00),
('Education Loan', 6.50, 2000000.00),
('Business Loan', 10.25, 10000000.00);

INSERT INTO Card_Type (card_name, annual_fee) VALUES
('Debit Card', 0.00),
('Credit Card - Silver', 1500.00),
('Credit Card - Gold', 3000.00),
('Credit Card - Platinum', 5000.00),
('Virtual Debit Card', 0.00);

INSERT INTO Service (service_name, service_description) VALUES
('Internet Banking', 'Online banking access'),
('Mobile Banking', 'Banking through mobile app'),
('SMS Alerts', 'Transaction notifications via SMS'),
('Cheque Book Facility', 'Cheque issuance and management'),
('Loan Account Access', 'Online loan account management');

INSERT INTO Customer (first_name, last_name, email, phone, date_of_birth) VALUES
('Rahul', 'Sharma', 'rahul.sharma@gmail.com', '9175551111', '1985-03-15'),
('Raj', 'Patel', 'raj.patel@gmail.com', '9175552222', '1990-07-22'),
('Anita', 'Kapoor', 'anita.kapoor@gmail.com', '9175553333', '1975-11-02'),
('Neha', 'Singh', 'neha.singh@gmail.com', '9175554444', '1995-01-10'),
('Amit', 'Gupta', 'amit.gupta@gmail.com', '9175555555', '1980-08-18'),
('Pooja', 'Mehta', 'pooja.mehta@gmail.com', '9175556666', '1993-12-05'),
('Priyanka', 'Das', 'priyanka.das@gmail.com', '9175557777', '1975-04-27');

INSERT INTO Employee (branch_id, first_name, last_name, role, hire_date) VALUES
(1, 'Nisha', 'Jha', 'Branch Manager', '2015-06-01'),
(2, 'Manish', 'Agarwal', 'Loan Officer', '2018-09-15'),
(3, 'Ravi', 'Yadav', 'Customer Executive', '2020-02-20'),
(4, 'Subhash', 'Bose', 'Teller', '2019-07-10'),
(5, 'Karthik', 'Iyer', 'Relationship Manager', '2021-11-01');

INSERT INTO Account (branch_id, account_type_id, account_number, balance, opened_date) VALUES
(1, 1, 'SB10001', 25000.00, '2018-04-10'),
(1, 2, 'CH20001', 12000.00, '2019-06-15'),
(2, 1, 'SB10002', 40000.00, '2020-01-20'),
(3, 3, 'FD30001', 150000.00, '2021-09-01'),
(2, 2, 'CH20002', 18000.00, '2020-08-12'),
(4, 4, 'SS40001', 6500.00, '2021-03-25'),
(5, 5, 'BC50001', 250000.00, '2019-10-05'),
(1, 5, 'BC50020', 500000.00, '2020-12-19');

INSERT INTO Transaction (account_id, transaction_type_id, amount) VALUES
(1, 1, 5000.00),
(1, 2, 2000.00),
(2, 1, 10000.00),
(3, 3, 7500.00),
(4, 1, 50000.00),
(1, 1, 3000.00),
(2, 2, 1500.00),
(3, 4, 1200.00),
(5, 1, 8000.00),
(6, 5, 450.00);

INSERT INTO Loan (loan_type_id, loan_amount, start_date, end_date) VALUES
(1, 2500000.00, '2020-01-01', '2040-01-01'),
(2, 300000.00, '2021-05-15', '2026-05-15'),
(3, 900000.00, '2022-02-01', '2029-02-01'),
(4, 1200000.00, '2021-06-10', '2031-06-10'),
(5, 4500000.00, '2020-09-01', '2035-09-01');

INSERT INTO Card (card_type_id, card_number, account_id, expiry_date) VALUES
(1, '4111111111111111', 1, '2028-12-31'),
(2, '5222222222222222', 1, '2027-06-30'),
(3, '6333333333333333', 2, '2029-03-31'),
(4, '7444444444444444', 3, '2030-01-31'),
(5, '8555555555555555', 4, '2029-09-30');

INSERT INTO Customer_Account (customer_id, account_id, ownership_type) VALUES
(1, 1, 'PRIMARY'),
(2, 2, 'PRIMARY'),
(3, 3, 'PRIMARY'),
(4, 4, 'PRIMARY'),
(1, 2, 'JOINT'),
(5, 5, 'PRIMARY'),
(6, 6, 'PRIMARY'),
(7, 7, 'PRIMARY');

INSERT INTO Customer_Branch (customer_id, branch_id) VALUES
(1, 1),
(2, 1),
(3, 2),
(4, 3),
(5, 4),
(6, 5),
(7, 2);

INSERT INTO Customer_Loan (customer_id, loan_id) VALUES
(1, 1),
(2, 2),
(3, 1),
(4, 3),
(5, 4),
(6, 5);

INSERT INTO Customer_Service (customer_id, service_id, subscription_date) VALUES
(1, 1, '2019-01-10'),
(1, 2, '2019-01-10'),
(2, 3, '2020-03-15'),
(3, 1, '2021-07-01'),
(4, 2, '2022-02-20'),
(5, 4, '2022-05-01'),
(6, 5, '2021-09-15'),
(7, 2, '2023-01-10');

-- ---------------------------------------------------------------------------------------

-- Creating VIEW

-- View 1: Summary / Aggregation View
-- Total Transactions and Account Balances per Branch
CREATE VIEW vw_branch_transaction_summary AS
SELECT b.branch_id, b.branch_name, COUNT(t.transaction_id) AS total_transactions,
    SUM(t.amount) AS total_transaction_amount, SUM(a.balance) AS total_account_balance
FROM Branch b
JOIN Account a ON b.branch_id = a.branch_id
LEFT JOIN Transaction t ON a.account_id = t.account_id
GROUP BY b.branch_id, b.branch_name;

select * from vw_branch_transaction_summary;
	
	
-- View 2: Performance / Trend View
-- Monthly Transaction Trends    
CREATE VIEW vw_monthly_transaction_trends AS
SELECT DATE_FORMAT(transaction_date, '%Y-%m') AS transaction_month,
    COUNT(transaction_id) AS transaction_count, SUM(amount) AS total_transaction_amount
FROM Transaction
GROUP BY DATE_FORMAT(transaction_date, '%Y-%m')
ORDER BY transaction_month;
    
 select * from vw_monthly_transaction_trends;   
-- --------------------------------------------------------------------------------------

-- Advance SQL Queries

-- Query 1: Top Customers by Total Transaction Value
    
SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(t.amount) AS total_transaction_amount
FROM Customer c
JOIN Customer_Account ca ON c.customer_id = ca.customer_id
JOIN Account a ON ca.account_id = a.account_id
JOIN Transaction t ON a.account_id = t.account_id
GROUP BY c.customer_id, customer_name
HAVING SUM(t.amount) > 10000
ORDER BY total_transaction_amount DESC;


-- Query 2: Account Balance Classification

SELECT account_id, balance,
    CASE 
        WHEN balance < 10000 THEN 'Low Balance'
        WHEN balance BETWEEN 10000 AND 50000 THEN 'Medium Balance'
        ELSE 'High Balance'
    END AS balance_category
FROM Account;


-- Query 3: Customers with More Than One Account

SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name
FROM Customer c
WHERE (
    SELECT COUNT(*)
    FROM Customer_Account ca
    WHERE ca.customer_id = c.customer_id
) > 1;


-- Query 4: Ranking Accounts by Transaction Volume

SELECT a.account_id, COUNT(t.transaction_id) AS transaction_count,
    RANK() OVER (ORDER BY COUNT(t.transaction_id) DESC) AS transaction_rank
FROM Account a
JOIN Transaction t ON a.account_id = t.account_id
GROUP BY a.account_id;


-- Query 5: Loan Exposure by Loan Type

SELECT lt.loan_name, COUNT(l.loan_id) AS number_of_loans,
    SUM(l.loan_amount) AS total_loan_amount
FROM Loan l
JOIN Loan_Type lt ON l.loan_type_id = lt.loan_type_id
GROUP BY lt.loan_name
ORDER BY total_loan_amount DESC;


-- Stored Function: Customer Lifetime Transaction Value

DELIMITER $$
CREATE FUNCTION fn_customer_total_transactions(p_customer_id INT)
RETURNS DECIMAL(15,2)
DETERMINISTIC
BEGIN
    DECLARE total_amount DECIMAL(15,2);
    SELECT SUM(t.amount)
    INTO total_amount
    FROM Customer_Account ca
    JOIN Account a ON ca.account_id = a.account_id
    JOIN Transaction t ON a.account_id = t.account_id
    WHERE ca.customer_id = p_customer_id;
    RETURN IFNULL(total_amount, 0);
END$$
DELIMITER ;

select fn_customer_total_transactions(1);

-- Stored Procedure: Branch Performance Summary
DELIMITER $$
CREATE PROCEDURE sp_branch_performance_summary()
BEGIN
    SELECT 
        b.branch_id,
        b.branch_name,
        COUNT(t.transaction_id) AS total_transactions,
        SUM(t.amount) AS total_transaction_value,
        AVG(t.amount) AS average_transaction_amount
    FROM Branch b
    JOIN Account a ON b.branch_id = a.branch_id
    JOIN Transaction t ON a.account_id = t.account_id
    GROUP BY b.branch_id, b.branch_name
    ORDER BY total_transaction_value DESC;
END$$
DELIMITER ;

call sp_branch_performance_summary();

-- -------------------------------------------------------------------------------

-- Slow Query from Query 1

SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(t.amount) AS total_transaction_amount
FROM Customer c
JOIN Customer_Account ca ON c.customer_id = ca.customer_id
JOIN Account a ON ca.account_id = a.account_id
JOIN Transaction t ON a.account_id = t.account_id
GROUP BY c.customer_id, customer_name;



-- Optimization Strategy 1: Creating Indexes

CREATE INDEX idx_customer_account_customer 
    ON Customer_Account(customer_id);

CREATE INDEX idx_account_account_id 
    ON Account(account_id);

CREATE INDEX idx_transaction_account 
    ON Transaction(account_id);

CREATE INDEX idx_transaction_amount 
    ON Transaction(amount);
    
-- Optimization Strategy 2: Query Rewrite Using a Pre-Aggregation Subquery

SELECT c.customer_id, CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
    SUM(tx.total_amount) AS total_transaction_amount
FROM Customer c
JOIN Customer_Account ca ON c.customer_id = ca.customer_id
JOIN (
    SELECT account_id, SUM(amount) AS total_amount
    FROM Transaction
    GROUP BY account_id
) tx ON ca.account_id = tx.account_id
GROUP BY c.customer_id, customer_name;
    
