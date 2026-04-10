-- Xóa bảng nếu đã tồn tại
DROP TABLE IF EXISTS leave_requests CASCADE;
DROP TABLE IF EXISTS employees CASCADE;
DROP TABLE IF EXISTS users CASCADE;

-- Tạo bảng dữ liệu cho 'User'
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(50) NOT NULL CHECK (role IN ('ADMIN', 'USER')) -- Đã thêm check constraint
);

-- Tạo bảng dữ liệu cho 'Employee'
CREATE TABLE employees (
    id BIGSERIAL PRIMARY KEY,
    user_id BIGINT UNIQUE REFERENCES users(id) ON DELETE SET NULL, -- Liên kết 1-1 tới bảng users
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    department VARCHAR(50),
    position VARCHAR(50),
    salary DOUBLE PRECISION CHECK (salary >= 0),
    hire_date DATE,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, -- Thêm ngày tạo
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP  -- Thêm ngày cập nhật
);

-- Tạo bảng dữ liệu cho 'LeaveRequest'
CREATE TABLE leave_requests (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL,
    leave_note VARCHAR(500) NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING' CHECK (status IN ('PENDING', 'APPROVED', 'REJECTED')), -- Đã thêm check constraint
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP, -- Thêm ngày duyệt
    reviewed_by VARCHAR(255) REFERENCES users(username) ON DELETE SET NULL, -- Thêm tham chiếu người duyệt
    FOREIGN KEY (username) REFERENCES users(username) ON DELETE CASCADE -- Ràng buộc khoá ngoại
);

-- INSERT DỮ LIỆU MOCK (1 Admin, 15 Users)
INSERT INTO users (username, password, role) VALUES 
('admin', 'admin123', 'ADMIN'),
('nguyen.vana', '123456', 'USER'),
('tran.thib', '123456', 'USER'),
('le.vanc', '123456', 'USER'),
('pham.thid', '123456', 'USER'),
('hoang.vane', '123456', 'USER'),
('vo.thif', '123456', 'USER'),
('phan.vang', '123456', 'USER'),
('vu.thih', '123456', 'USER'),
('dang.vani', '123456', 'USER'),
('bui.thik', '123456', 'USER'),
('do.vanl', '123456', 'USER'),
('ho.thim', '123456', 'USER'),
('ngo.vann', '123456', 'USER'),
('duong.thip', '123456', 'USER'),
('ly.vanq', '123456', 'USER');

-- INSERT DỮ LIỆU MOCK (15 Employees - có user_id map với users)
INSERT INTO employees (user_id, name, email, department, position, salary, hire_date) VALUES 
(2, 'Nguyễn Văn A', 'nguyen.vana@company.com', 'IT', 'Developer', 1500.0, '2022-01-10'),
(3, 'Trần Thị B', 'tran.thib@company.com', 'HR', 'Manager', 2000.0, '2021-05-15'),
(4, 'Lê Văn C', 'le.vanc@company.com', 'Finance', 'Accountant', 1200.0, '2022-08-01'),
(5, 'Phạm Thị D', 'pham.thid@company.com', 'Marketing', 'Designer', 1400.0, '2023-02-20'),
(6, 'Hoàng Văn E', 'hoang.vane@company.com', 'IT', 'Tester', 1100.0, '2023-06-12'),
(7, 'Võ Thị F', 'vo.thif@company.com', 'Operations', 'Coordinator', 1000.0, '2022-11-05'),
(8, 'Phan Văn G', 'phan.vang@company.com', 'IT', 'System Admin', 1800.0, '2020-03-30'),
(9, 'Vũ Thị H', 'vu.thih@company.com', 'HR', 'Recruiter', 1300.0, '2023-09-15'),
(10, 'Đặng Văn I', 'dang.vani@company.com', 'Finance', 'Analyst', 1600.0, '2021-12-01'),
(11, 'Bùi Thị K', 'bui.thik@company.com', 'Marketing', 'Content Writer', 1200.0, '2024-01-05'),
(12, 'Đỗ Văn L', 'do.vanl@company.com', 'Business', 'Sales', 1700.0, '2022-04-18'),
(13, 'Hồ Thị M', 'ho.thim@company.com', 'IT', 'Backend Dev', 1900.0, '2021-07-22'),
(14, 'Ngô Văn N', 'ngo.vann@company.com', 'Operations', 'Manager', 2200.0, '2020-09-10'),
(15, 'Dương Thị P', 'duong.thip@company.com', 'Business', 'Consultant', 1500.0, '2023-03-08'),
(16, 'Lý Văn Q', 'ly.vanq@company.com', 'IT', 'DevOps', 2100.0, '2020-11-25');

-- INSERT DỮ LIỆU MOCK (20 Leave Requests - Đã bổ sung reviewed_by và updated_at cho các status APPROVED/REJECTED)
INSERT INTO leave_requests (username, leave_note, start_date, end_date, status, created_at, updated_at, reviewed_by) VALUES 
('nguyen.vana', 'Nghỉ ốm (Viêm họng)', '2024-04-10', '2024-04-11', 'PENDING', '2024-04-08 08:30:00', NULL, NULL),
('tran.thib', 'Nghỉ phép năm đi du lịch cùng gia đình', '2024-05-01', '2024-05-05', 'APPROVED', '2024-04-05 14:20:00', '2024-04-05 16:30:00', 'admin'),
('le.vanc', 'Có việc gia đình đột xuất', '2024-04-09', '2024-04-09', 'APPROVED', '2024-04-08 09:00:00', '2024-04-08 10:00:00', 'admin'),
('pham.thid', 'Khám sức khỏe định kỳ ở Bạch Mai', '2024-04-15', '2024-04-15', 'PENDING', '2024-04-09 10:15:00', NULL, NULL),
('hoang.vane', 'Nghỉ bù OT tuần trước do release game', '2024-04-12', '2024-04-12', 'APPROVED', '2024-04-07 16:45:00', '2024-04-08 09:15:00', 'admin'),
('vo.thif', 'Bị ốm nhẹ, sốt xuất huyết xin nghỉ ngơi 1 ngày', '2024-04-08', '2024-04-08', 'APPROVED', '2024-04-07 20:10:00', '2024-04-08 08:20:00', 'admin'),
('phan.vang', 'Về quê bàn việc cưới xin rước dâu', '2024-04-20', '2024-04-22', 'PENDING', '2024-04-09 11:30:00', NULL, NULL),
('vu.thih', 'Tham gia khóa học nâng cao nghiệp vụ Digital', '2024-04-25', '2024-04-26', 'PENDING', '2024-04-09 13:00:00', NULL, NULL),
('dang.vani', 'Đưa người nhà đi bệnh viện', '2024-04-05', '2024-04-06', 'REJECTED', '2024-04-04 08:15:00', '2024-04-04 09:30:00', 'admin'),
('bui.thik', 'Chuyển nhà sang chung cư mới dọn đồ', '2024-04-18', '2024-04-18', 'PENDING', '2024-04-09 15:45:00', NULL, NULL),
('do.vanl', 'Xin nghỉ phép năm (Còn dư 5 ngày)', '2024-06-10', '2024-06-12', 'PENDING', '2024-04-09 09:20:00', NULL, NULL),
('ho.thim', 'Vợ sinh em bé (Chế độ nghỉ thai sản)', '2024-04-11', '2024-04-17', 'APPROVED', '2024-04-06 10:00:00', '2024-04-06 11:00:00', 'admin'),
('ngo.vann', 'Đau mắt đỏ cấp độ nặng', '2024-04-08', '2024-04-10', 'APPROVED', '2024-04-07 18:30:00', '2024-04-08 08:45:00', 'admin'),
('duong.thip', 'Thi sát hạch lấy bằng lái xe B2', '2024-04-19', '2024-04-19', 'PENDING', '2024-04-09 14:10:00', NULL, NULL),
('ly.vanq', 'Sửa chữa điện nước do chập cháy tại nhà', '2024-04-16', '2024-04-16', 'PENDING', '2024-04-09 16:50:00', NULL, NULL),
('nguyen.vana', 'Xin nghỉ 0.5 ngày chiều nay do sốt cao', '2024-03-25', '2024-03-25', 'APPROVED', '2024-03-25 08:00:00', '2024-03-25 09:00:00', 'admin'),
('tran.thib', 'Nghỉ phép cá nhân về ra mắt', '2024-03-10', '2024-03-11', 'APPROVED', '2024-03-05 10:00:00', '2024-03-05 15:20:00', 'admin'),
('pham.thid', 'Đăng ký kết hôn trên Phường', '2024-03-08', '2024-03-08', 'APPROVED', '2024-03-01 11:20:00', '2024-03-02 08:30:00', 'admin'),
('phan.vang', 'Lý do cá nhân (Bảo mật công ty)', '2024-02-15', '2024-02-16', 'REJECTED', '2024-02-10 14:00:00', '2024-02-11 10:15:00', 'admin'),
('hoang.vane', 'Tai nạn giao thông xây xát nhẹ, xin đi khám', '2024-04-02', '2024-04-03', 'APPROVED', '2024-04-01 17:30:00', '2024-04-02 08:00:00', 'admin');
