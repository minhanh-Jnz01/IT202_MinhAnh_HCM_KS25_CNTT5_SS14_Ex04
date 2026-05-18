USE RikkeiClinicDb;

DROP PROCEDURE IF EXISTS PayHospitalFee;
DELIMITER //

CREATE PROCEDURE PayHospitalFee(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message_text VARCHAR(255)
)
BEGIN

    DECLARE v_balance DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message_text = 'Lỗi: Hệ thống xử lý thất bại';
    END;

    START TRANSACTION;

    IF p_amount <= 0 THEN

        ROLLBACK;
        SET p_message_text = 'Lỗi: Số tiền thanh toán không hợp lệ';

    ELSE

        SELECT balance
        INTO v_balance
        FROM Wallets
        WHERE patient_id = p_patient_id;

        IF v_balance < p_amount THEN

            ROLLBACK;
            SET p_message_text = 'Lỗi: Số dư ví không đủ';

        ELSE

            UPDATE Wallets
            SET balance = balance - p_amount
            WHERE patient_id = p_patient_id;

            UPDATE Patient_Invoices
            SET total_due = total_due - p_amount
            WHERE patient_id = p_patient_id;

            COMMIT;

            SET p_message_text = 'Thanh toán thành công';

        END IF;

    END IF;

END //

DELIMITER ;

CALL PayHospitalFee(1, 100000, @message);
SELECT @message;

CALL PayHospitalFee(1, 999999999, @message);
SELECT @message;

CALL PayHospitalFee(1, -50000, @message);
SELECT @message;

SELECT * FROM Wallets;
SELECT * FROM Patient_Invoices;