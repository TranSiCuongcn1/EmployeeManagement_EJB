package com.employee.ejb;

import com.employee.entity.LeaveRequest;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.List;

@Stateless
public class LeaveRequestBean {

    @PersistenceContext(unitName = "EmployeePU")
    private EntityManager em;

    public void createRequest(LeaveRequest request) {
        em.persist(request);
    }

    // Lấy tất cả danh sách (cho ADMIN), sắp xếp mới nhất lên trên (Gmail style)
    public List<LeaveRequest> findAllOrderByDateDesc() {
        return em.createQuery("SELECT l FROM LeaveRequest l ORDER BY l.createdAt DESC", LeaveRequest.class)
                .getResultList();
    }

    // Lấy danh sách của 1 người dùng cụ thể, sắp xếp mới nhất lên trên
    public List<LeaveRequest> findByUsernameOrderByDateDesc(String username) {
        return em.createQuery("SELECT l FROM LeaveRequest l WHERE l.username = :user ORDER BY l.createdAt DESC", LeaveRequest.class)
                .setParameter("user", username)
                .getResultList();
    }

    public LeaveRequest findById(Long id) {
        return em.find(LeaveRequest.class, id);
    }

    public void updateStatus(Long id, String status) {
        LeaveRequest req = findById(id);
        if (req != null) {
            req.setStatus(status);
            em.merge(req);
        }
    }
    
    public void deleteRequest(Long id) {
        LeaveRequest req = findById(id);
        if (req != null) {
            em.remove(req);
        }
    }
}
