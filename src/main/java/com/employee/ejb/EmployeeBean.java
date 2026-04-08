package com.employee.ejb;

import com.employee.entity.Employee;
import javax.ejb.Stateless;
import javax.persistence.EntityManager;
import javax.persistence.PersistenceContext;
import javax.persistence.TypedQuery;
import java.util.List;

@Stateless
public class EmployeeBean {

    @PersistenceContext(unitName = "EmployeePU")
    private EntityManager em;

    public List<Employee> findWithFilters(String name, String department, int offset, int limit) {
        StringBuilder jpql = new StringBuilder("SELECT e FROM Employee e WHERE e.active = true");
        if (name != null && !name.isEmpty()) {
            jpql.append(" AND LOWER(e.name) LIKE LOWER(:name)");
        }
        if (department != null && !department.isEmpty()) {
            jpql.append(" AND LOWER(e.department) = LOWER(:dept)");
        }
        
        TypedQuery<Employee> query = em.createQuery(jpql.toString(), Employee.class);
        if (name != null && !name.isEmpty()) {
            query.setParameter("name", "%" + name + "%");
        }
        if (department != null && !department.isEmpty()) {
            query.setParameter("dept", department);
        }
        
        return query.setFirstResult(offset)
                    .setMaxResults(limit)
                    .getResultList();
    }

    public Employee findById(Long id) {
        return em.find(Employee.class, id);
    }

    public Employee findByEmail(String email) {
        List<Employee> result = em.createQuery(
            "SELECT e FROM Employee e WHERE e.email = :email", Employee.class)
            .setParameter("email", email)
            .getResultList();
        return result.isEmpty() ? null : result.get(0);
    }

    public Employee save(Employee employee) throws Exception {
        if (employee.getId() == null) {
            if (findByEmail(employee.getEmail()) != null) {
                throw new Exception("Email đã tồn tại!");
            }
            em.persist(employee);
            return employee;
        } else {
            Employee existingWithSameEmail = findByEmail(employee.getEmail());
            if (existingWithSameEmail != null && !existingWithSameEmail.getId().equals(employee.getId())) {
                throw new Exception("Email đã thuộc về nhân viên khác!");
            }
            return em.merge(employee);
        }
    }

    public void delete(Long id) {
        Employee employee = findById(id);
        if (employee != null) {
            employee.setActive(false);
            em.merge(employee);
        }
    }

    public Long countEmployees() {
        return em.createQuery("SELECT COUNT(e) FROM Employee e WHERE e.active = true", Long.class).getSingleResult();
    }
}
