CREATE DATABASE bt02_ss10;
USE bt02_ss10;
CREATE TABLE Patients (
    Patient_ID INT AUTO_INCREMENT PRIMARY KEY,
    Full_Name VARCHAR(100),
    Phone VARCHAR(20),
    Age INT,
    Address VARCHAR(255)
);

DELIMITER //
CREATE PROCEDURE SeedPatients()
BEGIN
    DECLARE i INT DEFAULT 1;
    WHILE i <= 500000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES (CONCAT('Patient ', i), CONCAT('090', i), FLOOR(RAND()*100), 'Ho Chi Minh City');
        SET i = i + 1;
    END WHILE;
END //
DELIMITER ;

-- Gọi procedure để nạp dữ liệu (Có thể mất một lúc để chạy xong)
CALL SeedPatients();

SELECT * FROM Patients WHERE Phone = '090250000';

EXPLAIN SELECT * FROM Patients WHERE Phone = '090250000';

DELIMITER //
CREATE PROCEDURE TestInsert1000()
BEGIN
    DECLARE j INT DEFAULT 1;
    WHILE j <= 1000 DO
        INSERT INTO Patients (Full_Name, Phone, Age, Address)
        VALUES ('New Patient', CONCAT('091', FLOOR(RAND()*1000000)), 25, 'Ha Noi');
        SET j = j + 1;
    END WHILE;
END //
DELIMITER ;

CALL TestInsert1000();

CREATE INDEX idx_phone ON Patients(Phone);

SELECT * FROM Patients WHERE Phone = '090250000';

EXPLAIN SELECT * FROM Patients WHERE Phone = '090250000';

CALL TestInsert1000();

-- Quản lý lo ngại là đúng, nhưng sự đánh đổi này là hoàn toàn xứng đáng trong bối cảnh phòng khám.
-- Nghiệp vụ tra cứu thông tin (SELECT) diễn ra liên tục với tần suất cao mỗi khi có bệnh nhân đến quầy. 
-- Trong khi đó, việc tiếp nhận mới (INSERT) thường diễn ra đơn lẻ, rải rác và việc chậm thêm vài chục mili-giây cho một thao tác thêm mới 
-- sẽ không gây ảnh hưởng tiêu cực đến trải nghiệm như việc bắt bệnh nhân đợi 3 giây cho mỗi lần tra cứu.