CREATE DATABASE ss14bai3;
USE ss14bai3;

DELIMITER $$

CREATE PROCEDURE ProcessPayment(
    IN p_patient_id INT,
    IN p_amount DECIMAL(18,2),
    OUT p_message VARCHAR(255)
)
BEGIN
    -- Biến lưu số dư hiện tại
    DECLARE v_current_balance DECIMAL(18,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_message = 'Lỗi hệ thống: Giao dịch thanh toán đã bị hủy để bảo toàn dữ liệu.';
    END;

    -- Kiểm tra số tiền âm hoặc bằng 0
    IF p_amount <= 0 THEN
        SET p_message = 'Thất bại: Số tiền thanh toán không hợp lệ (phải lớn hơn 0).';
    ELSE

        START TRANSACTION;

        -- Lấy số dư ví hiện tại và khóa dòng
        SELECT Balance INTO v_current_balance 
        FROM Wallets 
        WHERE PatientID = p_patient_id FOR UPDATE;

        -- Đối chiếu nghiệp vụ (Giải quyết Tình huống 2)
        IF v_current_balance < p_amount THEN
            SET p_message = 'Thất bại: Số dư ví không đủ để thực hiện giao dịch.';
            ROLLBACK;
        ELSE
            -- Thực thi trừ ví
            UPDATE Wallets 
            SET Balance = Balance - p_amount 
            WHERE PatientID = p_patient_id;

            -- Thực thi giảm nợ 
            UPDATE Patient_Invoices 
            SET TotalDue = TotalDue - p_amount 
            WHERE PatientID = p_patient_id;

            COMMIT;
            SET p_message = 'Thành công: Đã thanh toán viện phí.';
        END IF;
    END IF;
END 

$$ DELIMITER ;