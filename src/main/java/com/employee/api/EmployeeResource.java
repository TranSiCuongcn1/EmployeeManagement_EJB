package com.employee.api;

import com.employee.ejb.EmployeeBean;
import com.employee.entity.Employee;
import javax.inject.Inject;
import javax.ws.rs.*;
import javax.ws.rs.core.Context;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import java.util.List;

@Path("/employees")
@Secured
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class EmployeeResource {

    @Inject
    private EmployeeBean employeeBean;

    @GET
    public Response getAll(
            @QueryParam("name") String name,
            @QueryParam("department") String department,
            @QueryParam("page") @DefaultValue("1") int page,
            @QueryParam("size") @DefaultValue("10") int size) {
        
        int offset = (page - 1) * size;
        List<Employee> employees = employeeBean.findWithFilters(name, department, offset, size);
        return Response.ok(employees).build();
    }

    @GET
    @Path("/count")
    public Response getCount() {
        return Response.ok("{\"count\": " + employeeBean.countEmployees() + "}").build();
    }

    @GET
    @Path("/{id}")
    public Response getById(@PathParam("id") Long id) {
        Employee employee = employeeBean.findById(id);
        if (employee == null) {
            return Response.status(Response.Status.NOT_FOUND)
                           .entity("{\"error\": \"Nhân viên không tồn tại\"}").build();
        }
        return Response.ok(employee).build();
    }

    @POST
    public Response create(Employee employee, @Context javax.ws.rs.core.SecurityContext securityContext) {
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN).entity("{\"error\": \"Không có quyền thực hiện\"}").build();
        }
        try {
            employee.setActive(true);
            Employee saved = employeeBean.save(employee);
            return Response.status(Response.Status.CREATED).entity(saved).build();
        } catch (Exception e) {
            return Response.status(Response.Status.BAD_REQUEST)
                           .entity("{\"error\": \"" + e.getMessage() + "\"}").build();
        }
    }

    @PUT
    @Path("/{id}")
    public Response update(@PathParam("id") Long id, Employee employee, @Context javax.ws.rs.core.SecurityContext securityContext) {
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN).entity("{\"error\": \"Không có quyền thực hiện\"}").build();
        }
        Employee existing = employeeBean.findById(id);
        if (existing == null) {
            return Response.status(Response.Status.NOT_FOUND)
                           .entity("{\"error\": \"Không tìm thấy nhân viên\"}").build();
        }
        
        existing.setName(employee.getName());
        existing.setEmail(employee.getEmail());
        existing.setDepartment(employee.getDepartment());
        existing.setPosition(employee.getPosition());
        existing.setSalary(employee.getSalary());

        try {
            Employee updated = employeeBean.save(existing);
            return Response.ok(updated).build();
        } catch (Exception e) {
            return Response.status(Response.Status.BAD_REQUEST)
                           .entity("{\"error\": \"" + e.getMessage() + "\"}").build();
        }
    }

    @DELETE
    @Path("/{id}")
    public Response delete(@PathParam("id") Long id, @Context javax.ws.rs.core.SecurityContext securityContext) {
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN).entity("{\"error\": \"Không có quyền thực hiện\"}").build();
        }
        employeeBean.delete(id);
        return Response.noContent().build();
    }
}
