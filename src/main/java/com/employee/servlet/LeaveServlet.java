package com.employee.servlet;

import com.employee.ejb.LeaveRequestBean;
import com.employee.entity.LeaveRequest;

import javax.inject.Inject;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.Date;

@WebServlet(name = "LeaveServlet", urlPatterns = {"/leave/create", "/leave/approve", "/leave/reject"})
public class LeaveServlet extends HttpServlet {

    @Inject
    private LeaveRequestBean leaveRequestBean;

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        request.setCharacterEncoding("UTF-8");
        HttpSession session = request.getSession(false);
        if (session == null || session.getAttribute("username") == null) {
            response.sendRedirect(request.getContextPath() + "/login");
            return;
        }

        String path = request.getServletPath();
        if ("/leave/create".equals(path)) {
            String username = (String) session.getAttribute("username");
            String leaveNote = request.getParameter("leaveNote");
            String startDateStr = request.getParameter("startDate");
            String endDateStr = request.getParameter("endDate");

            SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
            try {
                Date startDate = sdf.parse(startDateStr);
                Date endDate = sdf.parse(endDateStr);
                
                LeaveRequest leaveReq = new LeaveRequest(username, leaveNote, startDate, endDate);
                leaveRequestBean.createRequest(leaveReq);
                
                response.sendRedirect(request.getContextPath() + "/dashboard?tab=leaves&msg=Nộp+đơn+xin+nghỉ+thành+công");
            } catch (ParseException e) {
                response.sendRedirect(request.getContextPath() + "/dashboard?tab=leaves&err=Ngày+tháng+không+hợp+lệ");
            }
        }
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null || !"ADMIN".equals(session.getAttribute("role"))) {
            response.sendRedirect(request.getContextPath() + "/dashboard?err=Không+có+quyền+thực+hiện");
            return;
        }

        String path = request.getServletPath();
        String idStr = request.getParameter("id");
        if (idStr != null && !idStr.isEmpty()) {
            Long id = Long.parseLong(idStr);
            if ("/leave/approve".equals(path)) {
                leaveRequestBean.updateStatus(id, "APPROVED");
                response.sendRedirect(request.getContextPath() + "/dashboard?tab=leaves&msg=Đã+duyệt+đơn+nghỉ+phép");
            } else if ("/leave/reject".equals(path)) {
                leaveRequestBean.updateStatus(id, "REJECTED");
                response.sendRedirect(request.getContextPath() + "/dashboard?tab=leaves&msg=Đã+từ+chối+đơn+nghỉ+phép");
            }
        }
    }
}
