-- Xóa bảng nếu đã tồn tại (Cẩn thận khi chạy lệnh này trên môi trường thực tế)
DROP TABLE IF EXISTS employees;
DROP TABLE IF EXISTS users;

-- Tạo bảng dữ liệu cho 'User'
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY,
    username VARCHAR(255) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(255), -- Ví dụ: ADMIN, USER
    status VARCHAR(50) DEFAULT 'PENDING' -- PENDING, APPROVED, REJECTED
);

-- Thêm một tài khoản admin mặc định (mật khẩu đang để clear-text, nếu hệ thống có mã hóa bcrypt/MD5, hãy sửa lại giá trị này)
INSERT INTO users (username, password, role, status) VALUES ('admin', 'admin123', 'ADMIN', 'APPROVED');

-- Tạo bảng dữ liệu cho 'Employee'
CREATE TABLE employees (
    id BIGSERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    department VARCHAR(50),
    position VARCHAR(50),
    salary DOUBLE PRECISION CHECK (salary >= 0),
    hire_date DATE,
    is_active BOOLEAN DEFAULT TRUE
);

-- Thêm một vài dữ liệu mẫu
INSERT INTO employees (name, email, department, position, salary, hire_date) 
VALUES 
    ('Nguyen Van A', 'nva@company.com', 'IT', 'Developer', 1500.0, '2024-01-10'),
    ('Tran Thi B', 'ttb@company.com', 'HR', 'Manager', 2000.0, '2023-05-15');
