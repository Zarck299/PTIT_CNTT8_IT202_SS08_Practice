CREATE DATABASE hospital_db;
USE hospital_db;
CREATE TABLE Patients(
    patient_id CHAR(5) PRIMARY KEY,
    patient_name VARCHAR(100) NOT NULL,
    patient_dob DATE NOT NULL,
    patient_phone VARCHAR(10) UNIQUE,
    patient_address VARCHAR(255),

    CHECK(patient_id REGEXP '^BN[0-9]{3}$')
);
CREATE TABLE Doctors(
    doctor_id CHAR(5) PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    doctor_specialty VARCHAR(100) NOT NULL,
    doctor_experience INT CHECK(doctor_experience >= 0),

    doctor_status BIT DEFAULT 1,

    CHECK(doctor_id REGEXP '^BS[0-9]{3}$')
);
CREATE TABLE Appointments(
    app_id CHAR(5) PRIMARY KEY,

    patient_id CHAR(5) NOT NULL,
    doctor_id CHAR(5) NOT NULL,

    app_date DATE NOT NULL,

    app_cost DECIMAL(12,2)
    CHECK(app_cost >= 0),

    app_status ENUM(
        'Pending',
        'Completed',
        'Cancelled'
    ) DEFAULT 'Pending',

    FOREIGN KEY(patient_id)
    REFERENCES Patients(patient_id),

    FOREIGN KEY(doctor_id)
    REFERENCES Doctors(doctor_id),

    CHECK(app_id REGEXP '^PK[0-9]{3}$')
);
CREATE TABLE Prescriptions(
    pres_id INT PRIMARY KEY AUTO_INCREMENT,

    app_id CHAR(5) UNIQUE,

    pres_medicine_details TEXT,

    pres_total_meds_cost DECIMAL(12,2)
    CHECK(pres_total_meds_cost >= 0),

    FOREIGN KEY(app_id)
    REFERENCES Appointments(app_id)
);
-- Thêm dữ liệu vào bảng:
INSERT INTO Patients
VALUES
('BN001','Nguyễn Thị Hà','2000-05-15','0901111222','Hà Nội'),
('BN002','Trần Thu Bình','1998-08-20','0912222333','Hải Phòng'),
('BN003','Lê Văn Chiến','1999-07-26','0983333444','Hà Nội'),
('BN004','Nguyễn Xuân Bách','1998-03-31','0964444555','Đà Nẵng'),
('BN005','Trần Minh Cường','1995-02-19','0975555666','Hà Nội');
INSERT INTO Doctors
VALUES
('BS001','Nguyễn Lân Việt','Tim mạch',18,1),
('BS002','Trần Ngọc Lương','Ngoại khoa',15,1),
('BS003','Nguyễn Chấn Hùng','Ung Bướu',16,0),
('BS004','Nguyễn Văn Liệu','Thần Kinh',13,1),
('BS005','Nguyễn Viết Tiến','Phụ khoa',12,1);
INSERT INTO Appointments
VALUES
('PK001','BN001','BS001','2026-05-13',500000,'Completed'),
('PK002','BN002','BS002','2026-04-16',300000,'Completed'),
('PK003','BN001','BS003','2026-03-29',700000,'Completed'),
('PK004','BN003','BS001','2026-05-13',400000,'Pending'),
('PK005','BN004','BS004','2026-04-12',200000,'Cancelled'),
('PK006','BN002','BS002','2026-05-08',300000,'Completed');
INSERT INTO Prescriptions(
    app_id,
    pres_medicine_details,
    pres_total_meds_cost
)
VALUES
('PK001','Aspirin, Beta-blocker',1500000),
('PK002','Vitamin C, Paracetamol',130000),
('PK003','Neurobion, Ginkgo Biloba',3500000);
-- 2.Cập nhật dữ liệu
-- Tăng 50000 cho bác sĩ tim:
UPDATE Appointments a
JOIN Doctors d
ON a.doctor_id = d.doctor_id
SET a.app_cost = a.app_cost + 50000
WHERE d.doctor_specialty = 'Tim mạch';
-- Xóa bác sĩ:
DELETE FROM Prescriptions
WHERE app_id IN (
    SELECT app_id
    FROM Appointments
    WHERE doctor_id = 'BS001'
);
DELETE FROM Appointments
WHERE doctor_id = 'BS001';
DELETE FROM Doctors
WHERE doctor_id = 'BS001';
-- 3.Truy vấn vận hành
-- Thông tin phiếu khám đã hoàn thành:
SELECT 
    app_id,
    doctor_id,
    app_date,
    app_cost
FROM Appointments

WHERE app_status = 'Completed'

ORDER BY app_date DESC;
-- Tìm bệnh nhân ở Hà Nội và số điện thoại là 090
SELECT 
    patient_id,
    patient_phone,
    patient_name
FROM Patients

WHERE patient_address = 'Hà Nội'
AND patient_phone LIKE '090%';
-- Lấy 3 người tiếp theo từ người thứ 3
SELECT 
    patient_id,
    patient_name,
    patient_dob
FROM Patients

LIMIT 2,3;
-- 4.Báo cáo thống kê:
-- Hóa đơn viện phí
SELECT 
    p.patient_id,
    p.patient_name,
    d.doctor_name,
    a.app_cost
    + IFNULL(pr.pres_total_meds_cost,0)
    AS total_payment
FROM Appointments a
JOIN Patients p
ON a.patient_id = p.patient_id
JOIN Doctors d
ON a.doctor_id = d.doctor_id
LEFT JOIN Prescriptions pr
ON a.app_id = pr.app_id;
-- KPI bác sĩ
SELECT 
    d.doctor_id,
    d.doctor_name,
    COUNT(a.app_id) AS total_appointments,
    SUM(a.app_cost) AS total_revenu
FROM Doctors d
JOIN Appointments a
ON d.doctor_id = a.doctor_id
GROUP BY 
    d.doctor_id,
    d.doctor_name
HAVING COUNT(a.app_id) >= 2;
-- Kiểm tra bác sĩ không kê thuốc
SELECT 
    a.app_id,
    a.patient_id,
    a.app_date
FROM Appointments a
LEFT JOIN Prescriptions p
ON a.app_id = p.app_id
WHERE a.app_status = 'Completed'
AND p.pres_id IS NULL;
-- 5.Phân tích dữ liệu
SELECT 
    doctor_id,
    doctor_name,
    doctor_experience
FROM Doctors
WHERE doctor_experience > (
    SELECT AVG(doctor_experience)
    FROM Doctors
);
-- Các bệnh nhân tạo phiếu nhưng chưa khám
SELECT DISTINCT
    p.patient_id,
    p.patient_name,
    p.patient_phone
FROM Patients p
JOIN Appointments a
ON p.patient_id = a.patient_id
WHERE a.app_status = 'Pending';