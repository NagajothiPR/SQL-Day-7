CREATE VIEW view_account_summary AS
SELECT account_id, customer_name, balance FROM accounts WHERE status = 'Active';

DELIMITER //
CREATE PROCEDURE transfer_funds(IN from_ac INT, IN to_ac INT, IN amt DECIMAL(10,2))
BEGIN
    START TRANSACTION;
    UPDATE accounts SET balance = balance - amt WHERE account_id = from_ac;
    UPDATE accounts SET balance = balance + amt WHERE account_id = to_ac;
    INSERT INTO transactions(account_id, type, amount) VALUES (from_ac, 'debit', amt);
    INSERT INTO transactions(account_id, type, amount) VALUES (to_ac, 'credit', amt);
    COMMIT;
END;
//

CREATE FUNCTION get_transaction_count(ac_id INT)
RETURNS INT
RETURN (SELECT COUNT(*) FROM transactions WHERE account_id = ac_id);

-- Abstraction
GRANT SELECT ON view_account_summary TO staff;
REVOKE SELECT ON accounts FROM staff;
