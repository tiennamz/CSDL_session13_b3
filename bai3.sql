CREATE TABLE Price_Changes_Log(
	log_change_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    FOREIGN KEY (medicine_id) REFERENCES medicines(medicine_id),
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    status_price VARCHAR(50),
    difference_price DECIMAL(18,2)

);


DELIMITER //
CREATE TRIGGER after_medicines_update
AFTER UPDATE ON medicines
FOR EACH ROW
BEGIN
	IF (OLD.price <> NEW.price) THEN
		IF NEW.price <=0 THEN
			SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = 'Lỗi: Giá thuốc mới không hợp lệ';
		ELSE 
			IF (OLD.price < NEW.price) THEN
				INSERT INTO Price_Changes_Log(medicine_id,old_price,new_price,status_price,difference_price)
				VALUES(NEW.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', NEW.price - OLD.price );
			ELSE 
				INSERT INTO Price_Changes_Log(medicine_id,old_price,new_price,status_price,difference_price)
				VALUES(NEW.medicine_id, OLD.price, NEW.price, 'GIẢM  GIÁ', OLD.price - NEW.price );
			END IF;
		END IF;
    END IF;
    
END //
DELIMITER ;

UPDATE medicines
SET price = 16000
WHERE medicine_id = 1;

UPDATE medicines
SET price = 1600
WHERE medicine_id = 1;

UPDATE medicines
SET stock = 1600
WHERE medicine_id = 1;

UPDATE medicines
SET price = -16000
WHERE medicine_id = 1;

-- bảng Price_Changes_Log sẽ gồm mã log, Mã thuốc, Giá cũ, Giá mới, Trạng thái (Tăng/Giảm), Số tiền chênh lệch. 
-- trigger sẽ kích hoạt khi mà thấy giá của thuốc có thay đổi và giá nhập vào > 0 
-- đầu tiên sẽ xem xem giá nhập vào(NEW) lớn hơn hay bé hơn giá mặc định(OLD), nếu lớn hơn thì trạng thái sẽ là 'TĂNG GIÁ' và tiền chênh lệnh = NEW - OLD, và ngược lại với giá OLD > NEW