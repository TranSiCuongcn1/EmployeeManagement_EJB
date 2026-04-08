// Base API URL (Do đây là file nhúng trực tiếp nên domain localhost:8080/employee-management/api là cố định)
const API_BASE = '/employee-management/api';

// Các Element trong DOM (HTML Variables)
const loginContainer = document.getElementById('login-container');
const dashboardContainer = document.getElementById('dashboard-container');
const loginForm = document.getElementById('login-form');
const registerForm = document.getElementById('register-form');
const loginErr = document.getElementById('login-error');
const employeeTableBody = document.getElementById('employee-table-body');
const logoutBtn = document.getElementById('logout-btn');

// Elements cho Modal Add/Edit
const employeeModal = document.getElementById('employee-modal');
const employeeForm = document.getElementById('employee-form');
const modalTitle = document.getElementById('modal-title');
const formError = document.getElementById('form-error');

// Lắng nghe sự kiện chạy khi trang đã load xong
document.addEventListener('DOMContentLoaded', () => {
    checkAuthentication();
});

/* ========================================================
   GIAI ĐOẠN 1: BẢO MẬT VÀ ĐĂNG NHẬP
======================================================== */
// Kiểm tra JWT Token lưu ở trình duyệt web (LocalStorage)
function checkAuthentication() {
    const token = localStorage.getItem('jwtToken');
    const role = localStorage.getItem('userRole');
    if (token) {
        showDashboard();
        document.getElementById('user-role-badge').textContent = role;
        
        // RBAC: Thay đổi tuỳ theo vai trò
        applyRoleBasedUI(role);

        fetchEmployees(); // Tải bảng nhân viên
        if (role === 'ADMIN') {
            fetchPendingAccounts(); // Tải bảng chờ duyệt
            
            // Tự động kiểm tra Notification mỗi 10 giây
            if (!window.notificationInterval) {
                window.notificationInterval = setInterval(fetchPendingAccounts, 10000);
            }
        }
    } else {
        if (window.notificationInterval) {
             clearInterval(window.notificationInterval);
             window.notificationInterval = null;
        }
        showLogin();
    }
}

function applyRoleBasedUI(role) {
    const adminOnlyElements = document.querySelectorAll('.admin-only');
    const adminNav = document.getElementById('admin-nav');
    
    if (role === 'ADMIN') {
        adminNav.classList.remove('hidden');
        adminOnlyElements.forEach(el => el.style.display = ''); // Hiện bằng default
    } else {
        adminNav.classList.add('hidden');
        adminOnlyElements.forEach(el => el.style.display = 'none'); // Ẩn hoàn toàn khỏi giao diện
    }
}

// Bật/tắt Tab Dashboard
function switchTab(tabName) {
    const navButtons = document.querySelectorAll('#admin-nav .auth-tab');
    navButtons.forEach(btn => btn.classList.remove('active'));

    document.getElementById('tab-employees').classList.add('hidden');
    document.getElementById('tab-approvals').classList.add('hidden');

    if (tabName === 'employees') {
        navButtons[0].classList.add('active');
        document.getElementById('tab-employees').classList.remove('hidden');
    } else {
        navButtons[1].classList.add('active');
        document.getElementById('tab-approvals').classList.remove('hidden');
    }
}

// Chuyển đổi giữa 2 form Đăng Nhập / Đăng Ký
function toggleAuth(type) {
    const tabs = document.querySelectorAll('.auth-tab');
    tabs.forEach(t => t.classList.remove('active'));
    loginErr.textContent = '';
    document.getElementById('reg-error').textContent = '';
    document.getElementById('reg-success').textContent = '';
    
    if (type === 'login') {
        tabs[0].classList.add('active');
        loginForm.classList.remove('hidden');
        registerForm.classList.add('hidden');
    } else {
        tabs[1].classList.add('active');
        loginForm.classList.add('hidden');
        registerForm.classList.remove('hidden');
    }
}

// Chuyển màn hình HTML (View)
function showLogin() {
    loginContainer.classList.remove('hidden');
    dashboardContainer.classList.add('hidden');
}

function showDashboard() {
    loginContainer.classList.add('hidden');
    dashboardContainer.classList.remove('hidden');
}

// Bắt sự kiện người dùng điền Form Đăng Nhập
loginForm.addEventListener('submit', async (e) => {
    e.preventDefault(); // Chặn tải lại trang tự do của form
    const user = document.getElementById('username').value;
    const pass = document.getElementById('password').value;

    try {
        // Gửi lệnh Login qua Server bằng Fetch API Javascript
        const res = await fetch(`${API_BASE}/auth/login`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username: user, password: pass })
        });

        if (res.ok) {
            const data = await res.json();
            // Lấy được Token do Server JavaEE rải ra
            localStorage.setItem('jwtToken', data.token);
            localStorage.setItem('userRole', data.role); // Ghi nhớ chức vụ
            loginErr.textContent = '';
            checkAuthentication();
            loginForm.reset();
        } else {
            const errorText = await res.text();
            loginErr.textContent = errorText.includes('error') ? JSON.parse(errorText).error : "Tài khoản không chính xác !";
        }
    } catch (err) {
        loginErr.textContent = "Không thể kết nối đến máy chủ Backend!";
    }
});

// Bắt sự kiện người dùng điền Form Đăng Ký
registerForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    const user = document.getElementById('reg-username').value;
    const pass = document.getElementById('reg-password').value;
    const role = document.getElementById('reg-role').value;
    const err = document.getElementById('reg-error');
    const succ = document.getElementById('reg-success');
    
    err.textContent = '';
    succ.textContent = 'Đang xử lý đăng ký...';
    try {
        const res = await fetch(`${API_BASE}/auth/register`, {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify({ username: user, password: pass, role: role })
        });
        if (res.ok || res.status === 201) {
            succ.textContent = 'Đăng ký thành công! Vui lòng chờ Admin phê duyệt.';
            registerForm.reset();
            setTimeout(() => toggleAuth('login'), 3500);
        } else {
            err.textContent = "Tên đăng nhập đã tồn tại trong CSDL!";
            succ.textContent = "";
        }
    } catch(e) {
         err.textContent = "Lỗi kết nối máy chủ!";
         succ.textContent = "";
    }
});

// Nút Đăng xuất
logoutBtn.addEventListener('click', () => {
    localStorage.removeItem('jwtToken'); // Vứt bỏ chìa khóa
    localStorage.removeItem('userRole');
    checkAuthentication();
    employeeTableBody.innerHTML = '';
    document.getElementById('approval-table-body').innerHTML = '';
});

/* ========================================================
   GIAI ĐOẠN 2: THAO TÁC QUẢN TRỊ NHÂN SỰ
======================================================== */
// Gắn ngầm Token vào mọi API Request để Server mở cửa
function getAuthHeaders() {
    return {
        'Content-Type': 'application/json',
        'Authorization': `Bearer ${localStorage.getItem('jwtToken')}`
    };
}

// Lấy danh sách GET Data
async function fetchEmployees() {
    try {
        const res = await fetch(`${API_BASE}/employees?page=1&size=50`, {
            headers: getAuthHeaders()
        });

        if (res.ok) {
            const data = await res.json();
            renderTable(data);
        } else {
            if(res.status === 401) {
                // Hết hạn Token, ép Logout
                logoutBtn.click();
            }
        }
    } catch (err) {
        console.error("Lỗi lấy dữ liệu:", err);
    }
}

// Xây khối giao diện Row Data (Lưới thông tin)
function renderTable(employees) {
    employeeTableBody.innerHTML = '';
    
    if (employees.length === 0) {
        employeeTableBody.innerHTML = `<tr><td colspan="7" style="text-align:center; color:#94a3b8">Bảng dữ liệu trống</td></tr>`;
        return;
    }

    employees.forEach(emp => {
        const tr = document.createElement('tr');
        const role = localStorage.getItem('userRole');
        const actionHtml = role === 'ADMIN' ? `
            <td class="admin-only">
                <div class="action-btns">
                    <button class="btn-edit" onclick="openEditModal(${emp.id}, '${emp.name}', '${emp.email}', '${emp.department || ''}', '${emp.position || ''}', ${emp.salary || 0})" title="Chỉnh sửa"><i class='bx bxs-edit-alt'></i></button>
                    <button class="btn-del" onclick="deleteEmployee(${emp.id})" title="Xoá mềm"><i class='bx bxs-trash'></i></button>
                </div>
            </td> ` : `<td class="admin-only" style="display:none"></td>`;

        tr.innerHTML = `
            <td style="font-weight: 600; color:var(--primary-color)">#${emp.id}</td>
            <td>${emp.name}</td>
            <td>${emp.email}</td>
            <td><span style="background:rgba(255,255,255,0.1); padding:4px 8px; border-radius:4px">${emp.department || 'N/A'}</span></td>
            <td>${emp.position || 'N/A'}</td>
            <td style="font-family: monospace; font-size: 1.1rem">$${emp.salary || 0}</td>
            ${actionHtml}
        `;
        employeeTableBody.appendChild(tr);
    });
}

// Xoá Employee bằng DELETE Http
async function deleteEmployee(id) {
    if (confirm("Chăm chắc chắn xoá bỏ nhân sự này khỏi danh sách?")) {
        const res = await fetch(`${API_BASE}/employees/${id}`, {
            method: 'DELETE',
            headers: getAuthHeaders()
        });
        if (res.ok || res.status === 204) {
             fetchEmployees(); // Refresh cái bảng
        } else {
             alert('Có lỗi xảy ra khi xóa!');
        }
    }
}

/* ========================================================
   GIAI ĐOẠN 3: XỬ LÝ MODAL POPUP (THÊM / SỬA CHỮA)
======================================================== */
function closeModal() {
    employeeModal.classList.add('hidden');
    employeeForm.reset();
    formError.textContent = '';
}

function openAddModal() {
    modalTitle.textContent = "Thêm Nhân Sự Mới (+)";
    document.getElementById('emp-id').value = '';
    employeeModal.classList.remove('hidden');
}

// Gọi bằng biến JS toàn cục (Inline HTML) để Auto-fill thông tin
function openEditModal(id, name, email, department, position, salary) {
    modalTitle.textContent = `Chỉnh sửa hồ sơ #${id}`;
    document.getElementById('emp-id').value = id;
    document.getElementById('emp-name').value = name;
    document.getElementById('emp-email').value = email;
    document.getElementById('emp-department').value = department;
    document.getElementById('emp-position').value = position;
    document.getElementById('emp-salary').value = salary;
    
    employeeModal.classList.remove('hidden');
}

// Hành động Gửi đi từ form Modal (Create vs Update)
employeeForm.addEventListener('submit', async (e) => {
    e.preventDefault();
    formError.textContent = 'Đang xử lý...';
    formError.style.color = '#fff';

    const id = document.getElementById('emp-id').value;
    const bodyData = {
        name: document.getElementById('emp-name').value,
        email: document.getElementById('emp-email').value,
        department: document.getElementById('emp-department').value,
        position: document.getElementById('emp-position').value,
        salary: parseFloat(document.getElementById('emp-salary').value)
    };

    // Kiểm tra thông minh: Nếu có ID nghĩa là đang SỬA (PUT), không có gì là THÊM (POST)
    const method = id ? 'PUT' : 'POST';
    const url = id ? `${API_BASE}/employees/${id}` : `${API_BASE}/employees`;

    try {
        const res = await fetch(url, {
            method: method,
            headers: getAuthHeaders(),
            body: JSON.stringify(bodyData)
        });

        if (res.ok || res.status === 201) {
            closeModal();
            fetchEmployees(); // Đổ lại Data lưới HTML
        } else {
            const errRes = await res.text();
            formError.style.color = '#fca5a5';
            formError.textContent = JSON.parse(errRes).error || "Máy chủ từ chối hành động.";
        }
    } catch (err) {
        formError.textContent = "Lỗi đường truyền JS.";
    }
});

/* ========================================================
   GIAI ĐOẠN 4: ADMIN APPROVE USERS
======================================================== */
async function fetchPendingAccounts() {
    try {
        const res = await fetch(`${API_BASE}/users/pending`, {
            headers: getAuthHeaders()
        });
        if (res.ok) {
            const data = await res.json();
            renderApprovalTable(data);
            
            // Cập nhật thông báo Notification cho tab (Badge đỏ)
            const badge = document.getElementById('pending-badge');
            if (data.length > 0) {
                badge.textContent = data.length;
                badge.style.display = 'inline';
            } else {
                badge.style.display = 'none';
            }
        }
    } catch(err) {
        console.error("Lỗi lấy danh sách đợi", err);
    }
}

function renderApprovalTable(users) {
    const tbody = document.getElementById('approval-table-body');
    tbody.innerHTML = '';
    if (users.length === 0) {
        tbody.innerHTML = `<tr><td colspan="5" style="text-align:center; color:#94a3b8">Không có tài khoản nào cần duyệt</td></tr>`;
        return;
    }

    users.forEach(u => {
        const tr = document.createElement('tr');
        tr.innerHTML = `
            <td>#${u.id}</td>
            <td style="font-weight: bold">${u.username}</td>
            <td><span style="background:rgba(74, 222, 128, 0.2); padding:4px 8px; border-radius:4px; color: #4ade80">${u.role}</span></td>
            <td><span style="background:rgba(250, 204, 21, 0.2); color:#facc15; padding:4px 8px; border-radius:4px">${u.status}</span></td>
            <td>
                <button class="btn-edit" style="background:#059669; border:none; padding:5px 10px; border-radius:4px; cursor:pointer; color:white; font-size:12px; margin-right:5px;" onclick="decideUser(${u.id}, 'approve')">Duyệt</button>
                <button class="btn-del" style="background:#ef4444; border:none; padding:5px 10px; border-radius:4px; cursor:pointer; color:white; font-size:12px;" onclick="decideUser(${u.id}, 'reject')">Từ chối</button>
            </td>
        `;
        tbody.appendChild(tr);
    });
}

async function decideUser(id, action) {
    if (!confirm(action === 'approve' ? "Xác nhận cấp quyền đăng nhập cho user này?" : "Bạn sẽ chặn user này?")) return;
    
    try {
        const res = await fetch(`${API_BASE}/users/${id}/${action}`, {
            method: 'PUT',
            headers: getAuthHeaders()
        });
        if (res.ok) {
            fetchPendingAccounts();
            alert(action === 'approve' ? 'Yêu cầu Đã được duyệt!' : 'Đã từ chối thành công.');
        } else {
            alert('Lỗi thao tác trên máy chủ.');
        }
    } catch(e) {
         alert('Lỗi kết nối server.');
    }
}
