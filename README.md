# Employee Management System

## Giới thiệu
Dự án **Employee Management System** là một ứng dụng web quản lý nhân sự được phát triển dựa trên nền tảng Java EE. Hệ thống hỗ trợ các tính năng chính như quản lý người dùng, phân quyền đăng nhập (Role-Based Access Control - RBAC) và quy trình quản lý nghỉ phép của nhân viên.

## Các công nghệ sử dụng
- **Backend:** Java EE 8 (EJB, Servlets, JPA - EclipseLink)
- **Frontend:** JSP, JSTL, HTML, CSS
- **Cơ sở dữ liệu:** PostgreSQL 
- **Application Server:** GlassFish hoặc Payara Server
- **Công cụ quản lý thư viện:** Maven

## Hướng dẫn cài đặt và chạy project

### Yêu cầu hệ thống
- **Java:** JDK 8 trở lên
- **Cơ sở dữ liệu:** PostgreSQL 
- **Server:** GlassFish Server (hoặc Payara)
- **IDE:** Khuyên dùng NetBeans (project đã có sẵn cấu hình) hoặc Eclipse / IntelliJ IDEA

### 1. Cài đặt Cơ sở dữ liệu
1. Tạo một database mới trong PostgreSQL với tên **`EmployeeManagement`**.
2. Mở Query Tool (như pgAdmin) và chạy lần lượt các file script nằm ở thư mục gốc của project để tạo bảng và dữ liệu mẫu:
   - Chạy file: `database_schema.sql`
   - Chạy tiếp file update: `update_database_v2.sql`
3. Cấu hình kết nối DB (nếu máy bạn dùng user/pass khác):
   - Mở file: `src/main/webapp/WEB-INF/glassfish-resources.xml`
   - Cập nhật lại các trường `serverName`, `portNumber`, `databaseName`, `User`, và `Password` sao cho đúng với máy của bạn. Mặc định dự án đang cấu hình:
     - Username: `postgres`
     - Password: `******`
     - Port: `5432`

### 2. Cài đặt và cấu hình Server
- Mở project này bằng IDE (NetBeans/Eclipse/IntelliJ).
- Đảm bảo bạn đã cài đặt/thêm **GlassFish** hoặc **Payara Server** vào mục Servers của IDE mà bạn sử dụng.

### 3. Build và Chạy dự án
1. Chọn tùy chọn **Clean and Build** project bằng Maven để tải các thư viện cần thiết và biên dịch dự án.
2. Chuột phải vào project và chọn **Run**. IDE sẽ tự động deploy file `.war` lên Application Server đã cấu hình.
3. Khi server khởi động xong, hãy mở trình duyệt và truy cập vào đường dẫn:
   ```
   http://localhost:8080/employee-management/
   ```
   *(Lưu ý: số port có thể thay đổi tùy thuộc vào cấu hình server của bạn, mặc định thường là 8080).*
