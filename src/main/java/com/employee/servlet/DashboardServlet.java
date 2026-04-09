package com.employee.servlet;

import com.employee.ejb.EmployeeBean;
import com.employee.ejb.LeaveRequestBean;
import com.employee.entity.Employee;
import com.employee.entity.LeaveRequest;

import javax.inject.Inject;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.util.List;

/**
 * Servlet chính hiển thị Dashboard.
 * GET /dashboard → Load danh sách nhân viên + tài khoản chờ duyệt (nếu ADMIN)
 */
@WebServlet(name = "DashboardServlet", urlPatterns = {"/dashboard"})
public class DashboardServlet extends HttpServlet {

    @Inject
    private EmployeeBean employeeBean;

    @Inject
    private LeaveRequestBean leaveRequestBean;


    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        
        String username = (String) session.getAttribute("username");
        String role = (String) session.getAttribute("role");

        // Lấy tham số tìm kiếm (nếu có)
        String searchName = request.getParameter("searchName");
        String searchDept = request.getParameter("searchDept");
        
        if (searchName == null) searchName = "";
        if (searchDept == null) searchDept = "";

        // Query danh sách nhân viên qua EJB
        List<Employee> employees = employeeBean.findWithFilters(
                searchName.isEmpty() ? null : searchName,
                searchDept.isEmpty() ? null : searchDept,
                0, 100
        );

        // Set attributes cho JSP
        request.setAttribute("employees", employees);
        request.setAttribute("username", username);
        request.setAttribute("role", role);
        // Tải danh sách đơn xin nghỉ phép (Dựa theo role)
        List<LeaveRequest> leaveRequests;
        if ("ADMIN".equals(role)) {
            leaveRequests = leaveRequestBean.findAllOrderByDateDesc();
        } else {
            leaveRequests = leaveRequestBean.findByUsernameOrderByDateDesc(username);
        }
        request.setAttribute("leaveRequests", leaveRequests);
        
        // Lấy tab hiện tại (employees hoặc leaves)
        String tab = request.getParameter("tab");
        if (tab == null) tab = "employees";
        request.setAttribute("activeTab", tab);


        // Lấy message thông báo (từ redirect)
        String msg = request.getParameter("msg");
        if (msg != null) {
            request.setAttribute("successMessage", msg);
        }
        String err = request.getParameter("err");
        if (err != null) {
            request.setAttribute("errorMessage", err);
        }

        request.getRequestDispatcher("/WEB-INF/jsp/dashboard.jsp").forward(request, response);
    }
}
