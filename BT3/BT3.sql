CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- 7. Bảng Kho Thuốc (Medicines)
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- Tạo bảng nhật ký thay đổi giá
CREATE TABLE Price_Changes_Log (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    medicine_id INT NOT NULL,
    old_price DECIMAL(18,2),
    new_price DECIMAL(18,2),
    change_type VARCHAR(20),
    price_difference DECIMAL(18,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (medicine_id) REFERENCES Medicines(medicine_id)
);

-- Chèn Thuốc
INSERT INTO Medicines (medicine_id, name, price, stock) VALUES
(1, 'Amoxicillin 500mg', 15000, 100),  -- Tồn kho nhiều
(2, 'Panadol Extra', 5000, 5);         -- Tồn kho ít

delimiter //

create trigger trg_After_Medicine
before update on Medicines
for each row 
begin
	-- Kiểm tra nếu giá mới âm hoặc bằng 0
    if new.price <=0 then
		signal sqlstate '45000'
        set message_text = 'Lỗi: Giá thuốc mới không hợp lệ';
	end if;
    
    -- Chỉ xử lý nếu giá có sự thay đổi
    if new.price <> old.price then
		if new.price > old.price then
			insert into Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
            values (OLD.medicine_id, OLD.price, NEW.price, 'TĂNG GIÁ', (NEW.price - OLD.price));
		elseif new.price < old.price then
			INSERT INTO Price_Changes_Log (medicine_id, old_price, new_price, change_type, price_difference)
            VALUES (OLD.medicine_id, OLD.price, NEW.price, 'GIẢM GIÁ', (OLD.price - NEW.price));
		end if;
	end if;
end //										

delimiter ;

-- Case 1: Tăng giá hợp lệ 
UPDATE Medicines SET price = 18000 WHERE medicine_id = 1;

-- Case 2: Giảm giá hợp lệ 
UPDATE Medicines SET price = 4000 WHERE medicine_id = 2;

-- Case 3: Cập nhật tồn kho (giá không đổi - không sinh log)
UPDATE Medicines SET stock = 150 WHERE medicine_id = 1;

-- Case 4: Nhập giá âm 
UPDATE Medicines SET price = -5000 WHERE medicine_id = 1;