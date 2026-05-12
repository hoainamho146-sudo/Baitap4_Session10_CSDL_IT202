CREATE DATABASE PharmacyDB;
USE PharmacyDB;

CREATE TABLE Pharmacy_Inventory (
    Inventory_ID INT AUTO_INCREMENT PRIMARY KEY,
    Drug_Name VARCHAR(255),
    Batch_Number VARCHAR(50),
    Expiry_Date DATE,
    Quantity INT
);

INSERT INTO Pharmacy_Inventory
(Drug_Name, Batch_Number, Expiry_Date, Quantity)
VALUES
('Paracetamol', 'B001', '2026-01-10', 500),
('Paracetamol', 'B002', '2025-08-20', 300),
('Amoxicillin', 'A101', '2025-12-15', 200),
('Vitamin C', 'V555', '2027-03-01', 1000),
('Paracetamol Extra', 'B003', '2025-07-01', 150);





CREATE INDEX idx_drug_name
ON Pharmacy_Inventory(Drug_Name);

CREATE INDEX idx_expiry_date
ON Pharmacy_Inventory(Expiry_Date);





EXPLAIN
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
AND Expiry_Date = '2025-08-20';





DROP INDEX idx_drug_name
ON Pharmacy_Inventory;

DROP INDEX idx_expiry_date
ON Pharmacy_Inventory;





CREATE INDEX idx_drug_expiry
ON Pharmacy_Inventory(Drug_Name, Expiry_Date);





EXPLAIN
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
AND Expiry_Date = '2025-08-20';





SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name = 'Paracetamol'
AND Expiry_Date = '2025-08-20';





EXPLAIN
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name LIKE '%mol%';





EXPLAIN
SELECT *
FROM Pharmacy_Inventory
WHERE Drug_Name LIKE 'Para%';





CREATE FULLTEXT INDEX idx_fulltext_drug
ON Pharmacy_Inventory(Drug_Name);





SELECT *
FROM Pharmacy_Inventory
WHERE MATCH(Drug_Name)
AGAINST('Paracetamol');

-- Giải thích hiện tượng Index bị "vô hiệu hóa" với LIKE '%keyword%'
-- Trong trường hợp này:
-- - Dấu % đứng đầu chuỗi khiến MySQL không thể xác định điểm bắt đầu tìm kiếm.
-- - Index được tổ chức theo thứ tự từ trái sang phải.
-- - Khi không xác định được ký tự đầu tiên, Database buộc phải quét gần như toàn bộ bảng.

-- Kết quả:
-- - Index gần như không còn tác dụng.
-- - EXPLAIN thường hiển thị kiểu quét ALL (Full Table Scan).
-- - Hiệu năng giảm mạnh khi dữ liệu lên đến hàng triệu dòng.

-- Đề xuất giải pháp khắc phục để tối ưu tìm kiếm theo tên (Ví dụ: Full-text Search hoặc tối ưu lại cấu trúc LIKE).
-- Giải pháp 1: Tối ưu lại LIKE
-- Nên sử dụng:
-- WHERE Drug_Name LIKE 'Para%'
-- Thay vì:
-- WHERE Drug_Name LIKE '%Para%'
-- Lý do:
-- - MySQL vẫn có thể sử dụng Index khi từ khóa nằm ở đầu chuỗi.
-- - Tốc độ tìm kiếm nhanh hơn đáng kể.

-- Giải pháp 2: Full-text Search

-- Tạo Full-text Index:

-- CREATE FULLTEXT INDEX idx_fulltext_drug
-- ON Pharmacy_Inventory(Drug_Name);

-- Tìm kiếm:

-- SELECT *
-- FROM Pharmacy_Inventory
-- WHERE MATCH(Drug_Name)
-- AGAINST('Paracetamol');

-- Ưu điểm:
-- - Tối ưu cho tìm kiếm văn bản lớn.
-- - Hỗ trợ tìm kiếm gần đúng.
-- - Hiệu quả hơn LIKE trên dữ liệu hàng triệu bản ghi.
-- - Phù hợp với hệ thống kho dược có số lượng thuốc rất lớn.
