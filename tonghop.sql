DELIMITER $$

CREATE PROCEDURE ProcessPrescription (
    IN p_patient_id INT,
    IN p_medicine_id INT,
    IN p_quantity INT,
    IN p_discount_code VARCHAR(50),
    OUT p_message VARCHAR(255)
)
BEGIN
    -- Biến cục bộ
    DECLARE v_price DECIMAL(18,2);
    DECLARE v_stock INT;
    DECLARE v_total DECIMAL(18,2);
    DECLARE v_final_amount DECIMAL(18,2);

    -- Lấy giá và tồn kho
    SELECT price, stock 
    INTO v_price, v_stock
    FROM Medicines
    WHERE medicine_id = p_medicine_id;

    -- Kiểm tra tồn kho
    IF v_stock < p_quantity THEN
        SET p_message = 'Thất bại: Kho không đủ thuốc';
    ELSE
        -- Trừ kho
        UPDATE Medicines
        SET stock = stock - p_quantity
        WHERE medicine_id = p_medicine_id;

        -- Tính tiền
        SET v_total = v_price * p_quantity;

        -- Giảm giá
        IF p_discount_code = 'NV-RIKKEI' THEN
            SET v_final_amount = v_total * 0.5;
        ELSE
            SET v_final_amount = v_total;
        END IF;

        -- Cập nhật công nợ
        UPDATE Patient_Invoices
        SET total_due = total_due + v_final_amount,
            last_updated = NOW()
        WHERE patient_id = p_patient_id;

        -- Thành công
        SET p_message = 'Thành công: Đã xử lý đơn thuốc';
    END IF;

END $$

DELIMITER ;