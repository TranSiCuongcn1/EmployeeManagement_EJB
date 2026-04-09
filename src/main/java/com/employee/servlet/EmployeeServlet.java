package com.employee.servlet;

import com.employee.ejb.EmployeeBean;
import com.employee.entity.Employee;

import javax.inject.Inject;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.net.URLEncoder;

/**
 * Servlet xử lý CRUD nhân viên (chỉ ADMIN).
 * POST /employee/add  → Thêm nhân viên mới
 * POST /employee/edit → Cập nhật nhân viên
 * GET  /employee/delete?id=X → Xóa mềm nhân viên
 */
@WebServlet(name = "EmployeeServlet", urlPatterns = {"/employee/*"})
public class EmployeeServlet extends HttpServlet {

    @Inject
    private EmployeeBean employeeBean;

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        String role = (String) session.getAttribute("role");
        
        if (!"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard?err=" + 
                    URLEncoder.encode("Bạn không có quyền thực hiện!", "UTF-8"));
            return;
        }

        String pathInfo = request.getPathInfo();
        
        if ("/delete".equals(pathInfo)) {
            String idStr = request.getParameter("id");
            if (idStr != null) {
                try {
                    Long id = Long.parseLong(idStr);
                    employeeBean.delete(id);
                    response.sendRedirect(request.getContextPath() + "/dashboard?msg=" + 
                            URLEncoder.encode("Đã xóa nhân viên thành công!", "UTF-8"));
                } catch (NumberFormatException e) {
                    response.sendRedirect(request.getContextPath() + "/dashboard?err=" + 
                            URLEncoder.encode("ID không hợp lệ!", "UTF-8"));
                }
            }
        } else {
            response.sendRedirect(request.getContextPath() + "/dashboard");
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        String role = (String) session.getAttribute("role");
        
        if (!"ADMIN".equals(role)) {
            response.sendRedirect(request.getContextPath() + "/dashboard?err=" + 
                    URLEncoder.encode("Bạn không có quyền thực hiện!", "UTF-8"));
            return;
        }

        String pathInfo = request.getPathInfo();

        try {
            if ("/add".equals(pathInfo)) {
                // Thêm nhân viên mới
                Employee emp = new Employee();
                emp.setName(request.getParameter("name"));
                emp.setEmail(request.getParameter("email"));
                emp.setDepartment(request.getParameter("department"));
                emp.setPosition(request.getParameter("position"));
                
                String salaryStr = request.getParameter("salary");
                if (salaryStr != null && !salaryStr.trim().isEmpty()) {
                    emp.setSalary(Double.parseDouble(salaryStr));
                }
                emp.setActive(true);

                employeeBean.save(emp);
                response.sendRedirect(request.getContextPath() + "/dashboard?msg=" + 
                        URLEncoder.encode("Thêm nhân viên thành công!", "UTF-8"));

            } else if ("/edit".equals(pathInfo)) {
                // Cập nhật nhân viên
                String idStr = request.getParameter("id");
                if (idStr == null || idStr.trim().isEmpty()) {
                    response.sendRedirect(request.getContextPath() + "/dashboard?err=" +
                            URLEncoder.encode("Thiếu ID nhân viên!", "UTF-8"));
                    return;
                }

                Long id = Long.parseLong(idStr);
                Employee existing = employeeBean.findById(id);
                if (existing == null) {
                    response.sendRedirect(request.getContextPath() + "/dashboard?err=" +
                            URLEncoder.encode("Không tìm thấy nhân viên!", "UTF-8"));
                    return;
                }

                existing.setName(request.getParameter("name"));
                existing.setEmail(request.getParameter("email"));
                existing.setDepartment(request.getParameter("department"));
                existing.setPosition(request.getParameter("position"));
                
                String salaryStr = request.getParameter("salary");
                if (salaryStr != null && !salaryStr.trim().isEmpty()) {
                    existing.setSalary(Double.parseDouble(salaryStr));
                }

                employeeBean.save(existing);
                response.sendRedirect(request.getContextPath() + "/dashboard?msg=" + 
                        URLEncoder.encode("Cập nhật nhân viên thành công!", "UTF-8"));

            } else {
                response.sendRedirect(request.getContextPath() + "/dashboard");
            }
        } catch (Exception e) {
            response.sendRedirect(request.getContextPath() + "/dashboard?err=" + 
                    URLEncoder.encode("Lỗi: " + e.getMessage(), "UTF-8"));
        }
    }
}
