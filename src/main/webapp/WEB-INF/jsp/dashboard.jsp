<%@ page contentType="text/html;charset=UTF-8" language="java" %>
<%@ taglib prefix="c" uri="http://java.sun.com/jsp/jstl/core" %>
<%@ taglib prefix="fn" uri="http://java.sun.com/jsp/jstl/functions" %>
<!DOCTYPE html>
<html lang="vi">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Dashboard - Employee Management System</title>
    <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@300;400;500;600;700&display=swap" rel="stylesheet">
    <link href='https://unpkg.com/boxicons@2.1.4/css/boxicons.min.css' rel='stylesheet'>
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
</head>
<body>

    <!-- Đồ họa Background phát sáng mờ -->
    <div class="blob blob-1"></div>
    <div class="blob blob-2"></div>

    <!-- KHU VỰC DASHBOARD -->
    <section id="dashboard-container" class="glass-panel" style="max-width: 1100px; display: block;">
        <div class="dash-header">
            <div class="dash-title">
                <h2><i class='bx bxs-dashboard'></i> Hệ thống Quản trị</h2>
                <div class="badge">${role}</div>
            </div>

            <div class="dash-actions" style="margin-top:15px">
                <c:if test="${role == 'ADMIN'}">
                    <button class="btn-primary" onclick="openAddModal()"><i class='bx bx-plus'></i> Thêm mới</button>
                </c:if>
                <a href="${pageContext.request.contextPath}/logout" class="btn-danger" style="text-decoration:none;">
                    <i class='bx bx-log-out-circle'></i> Thoát
                </a>
            </div>
        </div>

        <!-- Thông báo thành công / lỗi -->
        <c:if test="${not empty successMessage}">
            <div style="background:rgba(34,197,94,0.2); color:#4ade80; padding:12px 18px; border-radius:10px; margin-bottom:15px; text-align:center; font-size:0.9rem;">
                <i class='bx bx-check-circle'></i> ${successMessage}
            </div>
        </c:if>
        <c:if test="${not empty errorMessage}">
            <div style="background:rgba(239,68,68,0.2); color:#fca5a5; padding:12px 18px; border-radius:10px; margin-bottom:15px; text-align:center; font-size:0.9rem;">
                <i class='bx bx-error-circle'></i> ${errorMessage}
            </div>
        </c:if>

        <div id="dash-nav" class="auth-tabs" style="margin-top:0px; margin-bottom: 20px;">
            <a href="${pageContext.request.contextPath}/dashboard?tab=employees" 
               class="auth-tab ${empty activeTab || activeTab == 'employees' ? 'active' : ''}"
               style="text-decoration:none; text-align:center;">
                <i class='bx bx-group'></i> Nhân viên
            </a>
            <a href="${pageContext.request.contextPath}/dashboard?tab=leaves" 
               class="auth-tab ${activeTab == 'leaves' ? 'active' : ''}"
               style="text-decoration:none; text-align:center;">
                <i class='bx bx-envelope'></i> Đơn xin nghỉ
            </a>
        </div>

        <!-- ============ DANH SÁCH NHÂN VIÊN ============ -->
        <c:if test="${empty activeTab || activeTab == 'employees'}">
        
            <!-- THANH TÌM KIẾM -->
            <div class="search-bar" id="search-bar-area">
                <form method="GET" action="${pageContext.request.contextPath}/dashboard" style="display:flex; gap:12px; flex-wrap:wrap; width:100%; align-items:center;">
                    <div class="search-input-wrap">
                        <i class='bx bx-search'></i>
                        <input type="text" name="searchName" placeholder="Tìm theo tên nhân viên..." 
                               value="${fn:escapeXml(searchName)}">
                    </div>
                    <div class="search-input-wrap">
                        <i class='bx bx-buildings'></i>
                        <select name="searchDept">
                            <option value="">-- Tất cả phòng ban --</option>
                            <option value="IT" ${searchDept == 'IT' ? 'selected' : ''}>IT</option>
                            <option value="HR" ${searchDept == 'HR' ? 'selected' : ''}>HR</option>
                            <option value="Finance" ${searchDept == 'Finance' ? 'selected' : ''}>Finance</option>
                            <option value="Marketing" ${searchDept == 'Marketing' ? 'selected' : ''}>Marketing</option>
                            <option value="Operations" ${searchDept == 'Operations' ? 'selected' : ''}>Operations</option>
                        </select>
                    </div>
                    <button type="submit" class="btn-primary" style="padding:11px 20px;">
                        <i class='bx bx-search'></i> Tìm
                    </button>
                    <c:if test="${not empty searchName || not empty searchDept}">
                        <a href="${pageContext.request.contextPath}/dashboard" class="btn-danger btn-small" style="text-decoration:none; padding:11px 16px;">
                            <i class='bx bx-x'></i> Xóa lọc
                        </a>
                    </c:if>
                </form>
                <c:if test="${not empty searchName || not empty searchDept}">
                    <p class="search-count">Tìm thấy ${resultCount} kết quả</p>
                </c:if>
            </div>

            <!-- BẢNG DỮ LIỆU NHÂN VIÊN -->
            <div class="table-wrapper">
                <table>
                    <thead>
                        <tr>
                            <th>ID</th>
                            <th>Họ tên</th>
                            <th>Email</th>
                            <th>Phòng ban</th>
                            <th>Chức vụ</th>
                            <th>Lương cơ bản ($)</th>
                            <c:if test="${role == 'ADMIN'}">
                                <th>Hành động</th>
                            </c:if>
                        </tr>
                    </thead>
                    <tbody>
                        <c:choose>
                            <c:when test="${empty employees}">
                                <tr>
                                    <td colspan="7" style="text-align:center; color:#94a3b8; padding:30px">
                                        <i class='bx bx-search-alt' style="font-size:2rem; margin-bottom:8px; display:block"></i>
                                        Không tìm thấy kết quả phù hợp
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="emp" items="${employees}">
                                    <tr>
                                        <td style="font-weight: 600; color:var(--primary-color)">#${emp.id}</td>
                                        <td>${fn:escapeXml(emp.name)}</td>
                                        <td>${fn:escapeXml(emp.email)}</td>
                                        <td>
                                            <span style="background:rgba(255,255,255,0.1); padding:4px 8px; border-radius:4px">
                                                ${not empty emp.department ? fn:escapeXml(emp.department) : 'N/A'}
                                            </span>
                                        </td>
                                        <td>${not empty emp.position ? fn:escapeXml(emp.position) : 'N/A'}</td>
                                        <td style="font-family: monospace; font-size: 1.1rem">$${emp.salary != null ? emp.salary : 0}</td>
                                        <c:if test="${role == 'ADMIN'}">
                                            <td>
                                                <div class="action-btns">
                                                    <button class="btn-edit" onclick="openEditModal('${emp.id}', '${fn:escapeXml(emp.name)}', '${fn:escapeXml(emp.email)}', '${fn:escapeXml(emp.department)}', '${fn:escapeXml(emp.position)}', '${emp.salary}')" title="Chỉnh sửa">
                                                        <i class='bx bxs-edit-alt'></i>
                                                    </button>
                                                    <a href="${pageContext.request.contextPath}/employee/delete?id=${emp.id}" 
                                                       class="btn-del" title="Xoá mềm"
                                                       onclick="return confirm('Bạn chắc chắn muốn xóa nhân viên này?');"
                                                       style="display:flex; align-items:center; justify-content:center; padding:6px; border-radius:6px; text-decoration:none;">
                                                        <i class='bx bxs-trash'></i>
                                                    </a>
                                                </div>
                                            </td>
                                        </c:if>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </c:if>

        <!-- ============ TAB ĐƠN XIN NGHỈ (GMAIL INBOX STYLE) ============ -->
        <c:if test="${activeTab == 'leaves'}">
            <c:if test="${role == 'USER'}">
                <div class="dash-actions" style="margin-bottom:15px">
                    <button class="btn-primary" onclick="openLeaveModal()"><i class='bx bx-edit-alt'></i> Tạo Đơn Xin Nghỉ</button>
                </div>
            </c:if>
            
            <div class="table-wrapper">
                <table class="inbox-table">
                    <tbody>
                        <c:choose>
                            <c:when test="${empty leaveRequests}">
                                <tr>
                                    <td style="text-align:center; color:#94a3b8; padding:50px">
                                        <i class='bx bx-envelope-open' style="font-size:3rem; margin-bottom:15px; display:block"></i>
                                        Khay thư trống
                                    </td>
                                </tr>
                            </c:when>
                            <c:otherwise>
                                <c:forEach var="req" items="${leaveRequests}">
                                    <tr class="inbox-row ${req.status == 'PENDING' ? 'unread' : ''}" style="cursor: pointer;" onclick="viewLeaveDetail(this)">
                                        <td style="display:none;" class="leave-data" 
                                            data-id="${req.id}" 
                                            data-username="${fn:escapeXml(req.username)}" 
                                            data-status="${req.status}" 
                                            data-note="${fn:escapeXml(req.leaveNote)}" 
                                            data-start="${req.startDate}" 
                                            data-end="${req.endDate}" 
                                            data-created="${fn:substring(req.createdAt, 0, 16)}">
                                        </td>
                                        <td class="inbox-sender" style="width: 15%; white-space: nowrap;">
                                            <i class='bx bxs-user-circle' style="color:var(--primary-color);"></i> <b>${fn:escapeXml(req.username)}</b>
                                        </td>
                                        <td class="inbox-subject">
                                            <span class="badge status-${fn:toLowerCase(req.status)}" style="margin-right:10px; font-size: 11px;">${req.status}</span>
                                            <span class="note-text" style="margin-right:10px;">${fn:escapeXml(req.leaveNote)}</span>
                                            <span class="date-range" style="color: var(--text-muted); font-size: 0.85rem;">[ ${req.startDate} đến ${req.endDate} ]</span>
                                        </td>
                                        <td class="inbox-date" style="width: 15%; text-align: right; color: var(--text-muted); font-size: 0.9rem;">
                                            <c:out value="${fn:substring(req.createdAt, 0, 16)}"/>
                                        </td>
                                        <c:if test="${role == 'ADMIN'}">
                                            <td class="inbox-actions" style="width: 20%; text-align: right;" onclick="event.stopPropagation();">
                                                <c:if test="${req.status == 'PENDING'}">
                                                    <a href="${pageContext.request.contextPath}/leave/approve?id=${req.id}" class="btn-small" style="background:rgba(5, 150, 105, 0.2); color:#4ade80; border: 1px solid #059669; text-decoration:none; padding:4px 8px; margin-right:5px;"><i class='bx bx-check'></i> Duyệt</a>
                                                    <a href="${pageContext.request.contextPath}/leave/reject?id=${req.id}" class="btn-small" style="background:rgba(239, 68, 68, 0.2); color:#fca5a5; border: 1px solid #ef4444; text-decoration:none; padding:4px 8px;"><i class='bx bx-x'></i> Cấm</a>
                                                </c:if>
                                            </td>
                                        </c:if>
                                    </tr>
                                </c:forEach>
                            </c:otherwise>
                        </c:choose>
                    </tbody>
                </table>
            </div>
        </c:if>
    </section>

    <!-- POPUP MODAL (TẠO ĐƠN XIN NGHỈ PHÉP) -->
    <div id="leave-modal" class="modal-overlay hidden">
        <div class="modal-content glass-panel">
            <div class="modal-header">
                <h3 id="leave-modal-title">Viết đơn xin nghỉ phép</h3>
                <button class="close-btn" onclick="closeLeaveModal()"><i class='bx bx-x'></i></button>
            </div>
            <form id="leave-form" method="POST" action="${pageContext.request.contextPath}/leave/create">
                <div class="input-group">
                    <input type="text" name="leaveNote" placeholder="Loại nghỉ phép / Lý do cụ thể (Bắt buộc)" required maxlength="500">
                </div>
                <div class="input-group half">
                    <input type="date" name="startDate" placeholder="Từ ngày" required title="Ngày bắt đầu">
                    <input type="date" name="endDate" placeholder="Đến ngày" required title="Ngày kết thúc">
                </div>
                
                <button type="submit" class="btn-primary w-100"><i class='bx bx-send'></i> Gửi Đơn Xin Nghỉ</button>
            </form>
        </div>
    </div>

    <!-- POPUP MODAL (CHI TIẾT ĐƠN XIN NGHỈ PHÉP) -->
    <div id="leave-detail-modal" class="modal-overlay hidden">
        <div class="modal-content glass-panel" style="max-width: 500px;">
            <div class="modal-header">
                <h3>Chi Tiết Đơn Nghỉ <span id="detail-id" style="font-size: 0.9rem; color: var(--text-muted); font-weight: normal;"></span></h3>
                <button class="close-btn" onclick="closeLeaveDetailModal()"><i class='bx bx-x'></i></button>
            </div>
            <div class="leave-detail-body" style="padding: 10px 0; display: flex; flex-direction: column; gap: 15px;">
                <div style="display: flex; justify-content: space-between; align-items: center;">
                    <div style="font-size: 1.1rem;"><i class='bx bxs-user-circle' style="color:var(--primary-color);"></i> <b>Người gửi:</b> <span id="detail-username"></span></div>
                    <div><span id="detail-status" class="badge"></span></div>
                </div>
                <div style="background: rgba(255,255,255,0.05); padding: 15px; border-radius: 8px;">
                    <p style="margin: 0; color: var(--text-muted); font-size: 0.85rem; margin-bottom: 5px;">Lý do / Ghi chú:</p>
                    <p id="detail-note" style="margin: 0; white-space: pre-wrap; font-size: 1rem; line-height: 1.5;"></p>
                </div>
                <div style="display: flex; flex-direction: column; gap: 8px;">
                    <div><i class='bx bx-calendar'></i> <b>Thời gian nghỉ:</b> <span id="detail-start"></span> <i class='bx bx-right-arrow-alt'></i> <span id="detail-end"></span></div>
                    <div style="color: var(--text-muted); font-size: 0.85rem;"><i class='bx bx-time-five'></i> <b>Ngày nộp:</b> <span id="detail-created"></span></div>
                </div>
            </div>
        </div>
    </div>

    <!-- POPUP MODAL (THÊM / SỬA NHÂN VIÊN) - Chỉ ADMIN -->
    <c:if test="${role == 'ADMIN'}">
    <div id="employee-modal" class="modal-overlay hidden">
        <div class="modal-content glass-panel">
            <div class="modal-header">
                <h3 id="modal-title">Thêm Nhân Viên</h3>
                <button class="close-btn" onclick="closeModal()"><i class='bx bx-x'></i></button>
            </div>
            <form id="employee-form" method="POST" action="">
                <input type="hidden" id="emp-id" name="id">
                
                <div class="input-group">
                    <input type="text" id="emp-name" name="name" placeholder="Họ và Tên" required>
                </div>
                <div class="input-group">
                    <input type="email" id="emp-email" name="email" placeholder="Địa chỉ Email" required>
                </div>
                <div class="input-group half">
                    <input type="text" id="emp-department" name="department" placeholder="Phòng ban">
                    <input type="text" id="emp-position" name="position" placeholder="Chức vụ">
                </div>
                <div class="input-group">
                    <input type="number" step="0.01" id="emp-salary" name="salary" placeholder="Mức lương ($)" required>
                </div>
                
                <button type="submit" class="btn-primary w-100">Lưu thông tin</button>
            </form>
        </div>
    </div>
    </c:if>

    <!-- Script tối thiểu cho Modal -->
    <script>
        var contextPath = '${pageContext.request.contextPath}';

        function closeModal() {
            document.getElementById('employee-modal').classList.add('hidden');
            document.getElementById('employee-form').reset();
        }

        function openAddModal() {
            document.getElementById('modal-title').textContent = 'Thêm Nhân Sự Mới (+)';
            document.getElementById('emp-id').value = '';
            document.getElementById('employee-form').action = contextPath + '/employee/add';
            document.getElementById('employee-modal').classList.remove('hidden');
        }

        function openEditModal(id, name, email, department, position, salary) {
            document.getElementById('modal-title').textContent = 'Chỉnh sửa hồ sơ #' + id;
            document.getElementById('emp-id').value = id;
            document.getElementById('emp-name').value = name;
            document.getElementById('emp-email').value = email;
            document.getElementById('emp-department').value = department || '';
            document.getElementById('emp-position').value = position || '';
            document.getElementById('emp-salary').value = salary || 0;
            document.getElementById('employee-form').action = contextPath + '/employee/edit';
            document.getElementById('employee-modal').classList.remove('hidden');
        }

        // Đóng modal khi click bên ngoài
        document.addEventListener('click', function(e) {
            var empModal = document.getElementById('employee-modal');
            if (empModal && e.target === empModal) closeModal();
            
            var leaveModal = document.getElementById('leave-modal');
            if (leaveModal && e.target === leaveModal) closeLeaveModal();
            
            var leaveDetailModal = document.getElementById('leave-detail-modal');
            if (leaveDetailModal && e.target === leaveDetailModal) closeLeaveDetailModal();
        });
        
        function openLeaveModal() {
            document.getElementById('leave-form').reset();
            document.getElementById('leave-modal').classList.remove('hidden');
        }

        function closeLeaveModal() {
            document.getElementById('leave-modal').classList.add('hidden');
        }

        function viewLeaveDetail(rowElement) {
            var dataEl = rowElement.querySelector('.leave-data');
            if(!dataEl) return;
            
            var id = dataEl.getAttribute('data-id');
            var username = dataEl.getAttribute('data-username');
            var status = dataEl.getAttribute('data-status');
            var note = dataEl.getAttribute('data-note');
            var start = dataEl.getAttribute('data-start');
            var end = dataEl.getAttribute('data-end');
            var created = dataEl.getAttribute('data-created');

            document.getElementById('detail-id').textContent = '#' + id;
            document.getElementById('detail-username').textContent = username;
            document.getElementById('detail-status').textContent = status;
            document.getElementById('detail-status').className = 'badge status-' + status.toLowerCase();
            document.getElementById('detail-note').textContent = note;
            document.getElementById('detail-start').textContent = start;
            document.getElementById('detail-end').textContent = end;
            document.getElementById('detail-created').textContent = created;

            document.getElementById('leave-detail-modal').classList.remove('hidden');
        }

        function closeLeaveDetailModal() {
            document.getElementById('leave-detail-modal').classList.add('hidden');
        }
    </script>
</body>
</html>
