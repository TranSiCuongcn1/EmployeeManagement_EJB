package com.employee.ejb;

import com.employee.entity.User;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import java.util.List;

@Stateless
public class UserBean {

    @PersistenceContext(unitName = "EmployeePU")
    private EntityManager em;

    public User findByUsername(String username) {
        try {
            List<User> result = em.createQuery(
                "SELECT u FROM User u WHERE u.username = :user", User.class)
                .setParameter("user", username)
                .getResultList();
            return result.isEmpty() ? null : result.get(0);
        } catch (Exception e) {
            System.err.println("LỖI KHI TÌM USERNAME: " + e.getMessage());
            e.printStackTrace();
            return null;
        }
    }

    public User authenticate(String username, String password) {
        User user = findByUsername(username);
        if (user != null && user.getPassword().equals(password)) {
            return user;
        }
        return null;
    }

    public void save(User user) {
        try {
            em.persist(user);
            System.out.println("ĐÃ LƯU USER THÀNH CÔNG: " + user.getUsername());
        } catch (Exception e) {
            System.err.println("LỖI KHI LƯU USER VÀO DATABASE: " + e.getMessage());
            e.printStackTrace();
            throw e; // Ném lại để EJB Rollback
        }
    }

    public List<User> findPendingUsers() {
        return em.createQuery("SELECT u FROM User u WHERE u.status = 'PENDING'", User.class).getResultList();
    }

    public User findById(Long id) {
        return em.find(User.class, id);
    }

    public void updateStatus(Long id, String status) {
        User user = findById(id);
        if (user != null) {
            user.setStatus(status);
            em.merge(user);
        }
    }
}
