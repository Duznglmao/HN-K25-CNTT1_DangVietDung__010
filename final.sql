DROP DATABASE IF EXISTS FinalTestDe10;
CREATE DATABASE FinalTestDe10;
USE FinalTestDe10;

CREATE TABLE Customers (
	customer_id VARCHAR(10) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    phone_number VARCHAR(10) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL,
    join_date DATE NOT NULL DEFAULT (CURRENT_DATE)
);

CREATE TABLE Insurance_Packages (
	package_id VARCHAR(10) PRIMARY KEY,
    package_name VARCHAR(50) NOT NULL CHECK(
		package_name LIKE '%Sức khỏe%' OR
        package_name LIKE '%Ô tô%' OR
        package_name LIKE '%Nhân thọ%' OR
        package_name LIKE '%Du lịch%' OR
        package_name LIKE '%Tai nạn%'
    ),
    max_limit INT NOT NULL CHECK(max_limit > 0),
    base_premium INT NOT NULL CHECK(base_premium > 0)
);

CREATE TABLE Policies (
	policy_id VARCHAR(10) PRIMARY KEY,
    customer_id VARCHAR(10) NOT NULL,
    package_id VARCHAR(10) NOT NULL, 
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(10) NOT NULL CHECK(status IN('Active', 'Expired', 'Cancelled')),
	CONSTRAINT chk_policy_date CHECK(end_date > start_date),
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id) ON UPDATE CASCADE ON DELETE NO ACTION,
    FOREIGN KEY (package_id) REFERENCES Insurance_Packages(package_id) ON UPDATE CASCADE ON DELETE NO ACTION
);

CREATE TABLE Claims (
	claim_id VARCHAR(10) PRIMARY KEY,
    policy_id VARCHAR(10) NOT NULL,
    claim_date DATE NOT NULL DEFAULT (CURRENT_DATE),
    claim_amount INT NOT NULL CHECK(claim_amount > 0),
    status VARCHAR(10) NOT NULL DEFAULT 'Pending'
    CHECK(status IN('Pending', 'Approved', 'Rejected')),
    FOREIGN KEY (policy_id) REFERENCES Policies(policy_id)
);

CREATE TABLE Claim_Processing_Log (
	log_id VARCHAR(10) PRIMARY KEY,
    claim_id VARCHAR(10) NOT NULL,
    action_detail TEXT NOT NULL,
    recorded_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    processor VARCHAR(50) NOT NULL,
    FOREIGN KEY (claim_id) REFERENCES Claims(claim_id)
);

INSERT INTO Customers (customer_id, full_name, phone_number, email, join_date)
VALUES
	('C001', 'Nguyen Hoang Long', '0901112223', 'long.nh@gmail.com', '2024-01-15'),
    ('C002', 'Tran Thi Kim Anh', '0988877766', 'anh.tk@yahoo.com', '2024-03-10'),
    ('C003', 'Le Hoang Nam', '0903334445', 'nam.lh@outlook.com', '2025-05-20'),
    ('C004', 'Pham Minh Duc', '0355556667', 'duc.pm@gmail.com', '2025-08-12'),
    ('C005', 'Hoang Thu Thao', '0779998881', 'thao.ht@gmail.com', '2026-01-01');

INSERT INTO Insurance_Packages (package_id, package_name, max_limit, base_premium)
VALUES
	('PKG01', 'Bảo hiểm Sức khỏe Gold', 500000000, 5000000),
    ('PKG02', 'Bảo hiểm Ô tô Liberty', 1000000000, 15000000),
    ('PKG03', 'Bảo hiểm Nhân thọ An Bình', 2000000000, 25000000),
    ('PKG04', 'Bảo hiểm Du lịch Quốc tế', 100000000, 1000000),
    ('PKG05', 'Bảo hiểm Tai nạn 24/7', 200000000, 2500000);

INSERT INTO Policies (policy_id, customer_id, package_id, start_date, end_date, status)
VALUES
	('POL101', 'C001', 'PKG01', '2024-01-15', '2025-01-15', 'Expired'),
    ('POL102', 'C002', 'PKG02', '2024-03-10', '2026-03-10', 'Active'),
    ('POL103', 'C003', 'PKG03', '2025-05-20', '2035-05-20', 'Active'),
    ('POL104', 'C004', 'PKG04', '2025-08-12', '2025-09-12', 'Expired'),
    ('POL105', 'C005', 'PKG01', '2026-01-01', '2027-01-01', 'Active');

INSERT INTO Claims (claim_id, policy_id, claim_date, claim_amount, status)
VALUES
	('CLM901', 'POL102', '2024-06-15', 12000000, 'Approved'),
    ('CLM902', 'POL103', '2025-10-20', 50000000, 'Pending'),
    ('CLM903', 'POL101', '2024-11-05', 5500000, 'Approved'),
    ('CLM904', 'POL105', '2026-01-15', 2000000, 'Rejected'),
    ('CLM905', 'POL102', '2025-02-10', 120000000, 'Approved');

INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
VALUES
	('L001', 'CLM901', 'Đã nhận hồ sơ hiện trường', '2024-06-15 09:00:00', 'Admin_01'),
    ('L002', 'CLM901', 'Chấp nhận bồi thường xe tai nạn', '2024-06-20 14:30:00', 'Admin_01'),
    ('L003', 'CLM902', 'Đang thẩm định hồ sơ bệnh án', '2025-10-21 10:00:00', 'Admin_02'),
    ('L004', 'CLM904', 'Từ chối do lỗi cố ý của khách hàng', '2026-01-16 16:00:00', 'Admin_03'),
    ('L005', 'CLM905', 'Đã thanh toán qua chuyển khoản', '2025-02-15 08:30:00', 'Accountant_01');

-- 1.1 Viết câu lệnh tăng phí bảo hiểm cơ bản (base_premium) thêm 15% cho các gói bảo hiểm có hạn mức chi trả (max_limit) trên 500.000.000 VNĐ.
UPDATE Insurance_Packages
SET base_premium = base_premium * 1.15
WHERE max_limit > 500000000;

-- 1.2 Viết câu lệnh xóa các nhật ký xử lý bồi thường (Claim_Processing_Log) được ghi nhận trước ngày '2025-06-20'.
DELETE FROM Claim_Processing_Log
WHERE recorded_at < '2025-06-20';

-- 2.1 Liệt kê thông tin các hợp đồng có trạng thái 'Active' và có ngày kết thúc (end_date) trong năm 2026.
SELECT *
FROM Policies
WHERE status = 'Active'
AND YEAR(end_date) = 2026;

-- 2.2 Lấy thông tin khách hàng (họ tên, email) có tên chứa chữ 'Hoang' và tham gia bảo hiểm từ năm 2025 trở lại đây.
SELECT full_name, email
FROM Customers
WHERE full_name LIKE '%Hoang%'
AND YEAR(join_date) >= 2025;

-- 2.3 Sắp xếp claim_amount giảm dần, bỏ qua bản ghi đầu tiên, lấy 3 bản ghi tiếp theo.
SELECT *
FROM Claims
ORDER BY claim_amount DESC
LIMIT 3 OFFSET 1;

-- 3.1 Sử dụng LEFT JOIN để hiển thị cả hợp đồng chưa có yêu cầu bồi thường. Kết quả gồm: Tên khách hàng, Tên gói bảo hiểm, Ngày bắt đầu hợp đồng, Số tiền bồi thường (NULL nếu chưa có).
SELECT c.full_name AS Tên_khách_hàng, ip.package_name AS Tên_gói_bảo_hiểm, p.start_date AS Ngày_bắt_đầu, cl.claim_amount AS Số_tiền_bồi_thường
FROM Customers c
LEFT JOIN Policies p
ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages ip
ON p.package_id = ip.package_id
LEFT JOIN Claims cl
ON p.policy_id = cl.policy_id;

-- 3.2 Thống kê tổng số tiền bồi thường đã chi trả status = 'Approved' cho từng khách hàng. Chỉ hiển thị những người có tổng chi trả > 50.000.000 VNĐ.
SELECT c.full_name, SUM(cl.claim_amount) AS Tổng_số_tiền
FROM Customers c
JOIN Policies p
ON c.customer_id = p.customer_id
JOIN Claims cl
ON p.policy_id = cl.policy_id
WHERE cl.status = 'Approved'
GROUP BY c.full_name
HAVING Tổng_số_tiền > 50000000;

-- 3.3 Tìm gói bảo hiểm có số lượng khách hàng đăng ký nhiều nhất.
SELECT ip.package_name, COUNT(p.package_id) AS Số_lượng_đăng_ký
FROM Insurance_Packages ip
JOIN Policies p
ON ip.package_id = p.package_id
GROUP BY ip.package_name
ORDER BY Số_lượng_đăng_ký DESC
LIMIT 1;

-- 4.1 Tạo Composite Index tên idx_policy_status_date trên bảng Policies cho hai cột: status và start_date.
CREATE INDEX idx_policy_status_date ON Policies(status, start_date);

-- 4.2 Tạo View tên vw_customer_summary hiển thị: Tên khách hàng, Số lượng hợp đồng đang sở hữu, Tổng phí bảo hiểm định kỳ phải trả.
CREATE VIEW vw_customer_summary AS
SELECT c.full_name AS Tên_khách_hàng, COUNT(p.policy_id) AS Số_lượng_hợp_đồng, SUM(ip.base_premium) AS Tổng_phí_bảo_hiểm
FROM Customers c
LEFT JOIN Policies p
ON c.customer_id = p.customer_id
LEFT JOIN Insurance_Packages ip
ON p.package_id = ip.package_id
GROUP BY c.full_name;

SELECT *
FROM vw_customer_summary;

-- 5.1 Viết Trigger tên trg_after_claim_approved để tự động ghi log khi trạng thái yêu cầu bồi thường chuyển sang 'Approved'.
DELIMITER //
CREATE TRIGGER trg_after_claim_approved
AFTER UPDATE ON Claims
FOR EACH ROW
BEGIN
	DECLARE v_log_id VARCHAR(10);
    
    IF NEW.status = 'Approved' AND OLD.status != 'Approved' THEN
		SELECT CONCAT('L00', COUNT(*) + 1)
        INTO v_log_id
        FROM Claim_Processing_Log;
          
        INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
        VALUES (
			v_log_id, NEW.claim_id, 'Payment processed to customer', NOW(), 'Admin_01');
	END IF;
END 
// DELIMITER ;

-- 5.2 Viết Trigger ngăn chặn việc xóa hợp đồng nếu trạng thái của hợp đồng đó đang là 'Active'.
DELIMITER //
CREATE TRIGGER trg_before_delete_policy
BEFORE DELETE ON Policies
FOR EACH ROW
BEGIN
	IF OLD.status = 'Active' THEN
		SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Bạn không thể xóa hợp đồng đang hoạt động!';
	END IF;
END 
// DELIMITER ;

-- 6.1 Viết Stored Procedure sp_check_claim_limit để kiểm tra số tiền bồi thường có vượt quá hạn mức gói bảo hiểm hay không.
DELIMITER //
CREATE PROCEDURE sp_check_claim_limit (
	IN p_claim_id VARCHAR(10),
    OUT p_thongbao VARCHAR(20)
)
BEGIN
	DECLARE v_claim_amount INT DEFAULT 0;
    DECLARE v_max_limit INT DEFAULT 0;
    
    START TRANSACTION;
    
    SELECT cl.claim_amount, ip.max_limit
	INTO v_claim_amount, v_max_limit
    FROM Insurance_Packages ip
    JOIN Policies p
    ON ip.package_id = p.package_id
    JOIN Claims cl
    ON p.policy_id = cl.policy_id
    WHERE cl.claim_id = p_claim_id;
    
    IF v_claim_amount > v_max_limit THEN
		SET p_thongbao = 'Exceeded';
	ELSE
		SET p_thongbao = 'Valid';
	END IF;
    ROLLBACK;
END 
// DELIMITER ;
  
SET @msg = '';
CALL sp_check_claim_limit('CLM901', @msg);
SELECT @msg;

-- 6.2 Viết Stored Procedure sp_cancel_policy để hủy hợp đồng bảo hiểm, cập nhật trạng thái hợp đồng và ghi log xử lý.
DELIMITER //
CREATE PROCEDURE sp_cancel_policy (
	IN p_policy_id VARCHAR(10),
    IN p_claim_id VARCHAR(10),
    OUT p_thongbao VARCHAR(30)
)
BEGIN
	DECLARE v_policy_exists INT DEFAULT 0;
    DECLARE v_claim_exists INT DEFAULT 0;
    DECLARE v_log_id VARCHAR(10);
    
    START TRANSACTION;
    
    SELECT COUNT(*)
    INTO v_policy_exists
    FROM Policies
    WHERE policy_id = p_policy_id;
    
    SELECT COUNT(*)
    INTO v_claim_exists
    FROM Claims
    WHERE claim_id = p_claim_id
    AND policy_id = p_policy_id;
    
    IF v_policy_exists = 0 THEN
		SET p_thongbao = 'Policy not found';
        ROLLBACK;
	ELSEIF v_claim_exists = 0 THEN
		SET p_thongbao = 'Invalid claim for policy';
        ROLLBACK;
	ELSE
		UPDATE Policies
        SET status = 'Cancelled'
        WHERE policy_id = p_policy_id;
        
        SELECT CONCAT('L00', COUNT(*) + 5)
        INTO v_log_id
        FROM Claim_Processing_Log;
        
        INSERT INTO Claim_Processing_Log (log_id, claim_id, action_detail, recorded_at, processor)
        VALUES (
			v_log_id, p_claim_id, 'Customer requested cancellation', NOW(), 'Admin_01');
        
        SET p_thongbao = 'Cancelled successfully';
        COMMIT;
	END IF;
END 
// DELIMITER ;

SET @msg = '';
CALL sp_cancel_policy('POL102', 'CLM901', @msg);
SELECT @msg;