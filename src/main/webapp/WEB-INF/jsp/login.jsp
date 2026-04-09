<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Đăng nhập - Employee Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href='https://unpkg.com/boxicons@2.1.4/css/boxicons.min.css' rel='stylesheet'>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <!-- Đồ họa Background phát sáng mờ -->
    <div class="blob blob-1"></div>
    <div class="blob blob-2"></div>

    <!-- KHU VỰC LOGIN -->
    <section id="login-container" class="glass-panel active">
        <div class="login-header">
            <i class='bx bx-fingerprint'></i>
            <h2>ĐĂNG NHẬP HỆ THỐNG</h2>
        </div>

        <!-- FORM ĐĂNG NHẬP -->
        <form id="login-form" action="${pageContext.request.contextPath}/login" method="POST">
            <div class="input-group">
                <i class='bx bx-user'></i>
                <input type="text" name="username" placeholder="Tên đăng nhập" required>
            </div>
            <div class="input-group">
                <i class='bx bx-lock-alt'></i>
                <input type="password" name="password" placeholder="Mật khẩu" required>
            </div>
            <c:if test="${not empty errorMessage}">
                <p class="error-text">${errorMessage}</p>
            </c:if>
            <button type="submit" class="btn-primary w-100">Đăng Nhập <i class='bx bx-right-arrow-alt'></i></button>
        </form>
    </section>
</body>
</html>
