#PROJECT 2: Banking System 
#Scenario 
#Design a banking database with accounts, transactions, and loans. 
#Schema 
CREATE DATABASE banking_db; 
USE banking_db; 
CREATE TABLE customers ( 
customer_id INT PRIMARY KEY AUTO_INCREMENT, 
name VARCHAR(100), 
email VARCHAR(100) UNIQUE 
); 
CREATE TABLE accounts ( 
account_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_id INT, 
balance DECIMAL(12,2), 
account_type VARCHAR(20), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) 
); 
CREATE TABLE transactions ( 
transaction_id INT PRIMARY KEY AUTO_INCREMENT, 
account_id INT, 
type VARCHAR(10), 
amount DECIMAL(10,2), 
transaction_date DATE, 
FOREIGN KEY (account_id) REFERENCES accounts(account_id) 
); 
CREATE TABLE loans ( 
loan_id INT PRIMARY KEY AUTO_INCREMENT, 
customer_id INT, 
loan_amount DECIMAL(12,2), 
interest_rate DECIMAL(5,2), 
FOREIGN KEY (customer_id) REFERENCES customers(customer_id) );

INSERT INTO customers (name, email) VALUES
    ('Akash Anuragi',  'akash@gmail.com'),
    ('Priyanka Verma',   'priyanka@gmail.com'),
    ('Rahul Ojha',   'rahul@gmail.com'),
    ('Ayushi Garg',    'ayushi@gmail.com'),
    ('Sagar Singh', 'sagar@gmail.com');
    
    INSERT INTO accounts (customer_id, balance, account_type) VALUES
    (1, 25000.00, 'Savings'),
    (2, 50000.00, 'Current'),
    (3, 15000.00, 'Savings'),
    (4, 75000.00, 'Savings'),
    (5, 5000.00,  'Current');
    
    INSERT INTO transactions (account_id, type, amount, transaction_date) VALUES
    (1, 'Deposit',    10000.00, '2025-05-01'),
    (1, 'Withdrawal',  3000.00, '2025-05-10'),
    (2, 'Deposit',    20000.00, '2025-05-02'),
    (2, 'Deposit',    15000.00, '2025-05-15'),
    (3, 'Deposit',     8000.00, '2025-05-05'),
    (3, 'Withdrawal',  2000.00, '2025-05-20'),
    (4, 'Deposit',    30000.00, '2025-05-07');
    
    INSERT INTO loans (customer_id, loan_amount, interest_rate) VALUES
    (1, 100000.00, 8.50),
    (3,  50000.00, 9.00),
    (5, 200000.00, 7.75);
    
    #Questions 
#Basic 
#1. List all customers 
SELECT* FROM CUSTOMERS; 
#2. Show all savings accounts 
SELECT * FROM ACCOUNTS;
SELECT * from accounts where account_type='savings';

#Intermediate 
#3. Find total balance per customer  
SELECT* FROM customers;
SELECT* FROM ACCOUNTS;
SELECT  SUM(balance) AS total_balance , a.customer_id , name as customer_name from accounts as a join customers as c on a.customer_id= c.customer_id 
GROUP BY a.customer_id, customer_name;

#4. Show all transactions for a given account
select * from transactions;
SELECT account_type, type, transaction_date from accounts as a join transactions as t on a.account_id= t.account_id ORDER BY Transaction_date desc;

#Advanced 
#5. Find customers with highest total deposits
SELECT* FROM customers;  
SELECT c.name, c.customer_id, SUM(t.amount) AS highest_deposite from customers as c join 
accounts as a on c.customer_id= a.customer_id 
join transactions as t on a.account_id= t.account_id where t.type='deposit'GROUP BY c.name, c.customer_id
ORDER BY highest_deposite desc;

#6. Calculate interest for each loan  

SELECT* FROM LOANS;
SELECT loan_amount, interest_rate, loan_id , (loan_amount*interest_rate/100) as interest_amount from loans;
#7. Detect accounts with no transactions 
SELECT* FROM ACCOUNTS;
SELECT* FROM TRANSACTIONS;
SELECT a.account_id,
       a.customer_id,
       a.balance
 from accounts as a left join transactions as t ON a.account_id= t.account_id where t.transaction_id is null;
#8. Trigger → Prevent withdrawal if balance < amount 
 DELIMITER $$

CREATE TRIGGER prevent_overdraft
BEFORE INSERT ON transactions
FOR EACH ROW
BEGIN

    DECLARE current_balance DECIMAL(12,2);

    IF NEW.type = 'Withdrawal' THEN

        SELECT balance
        INTO current_balance
        FROM accounts
        WHERE account_id = NEW.account_id;

        IF current_balance < NEW.amount THEN
            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient Balance';
        END IF;

    END IF;

END $$

DELIMITER ;
