package com.employee.api;

import com.employee.ejb.UserBean;
import com.employee.entity.User;
import javax.inject.Inject;
import javax.ws.rs.*;
import javax.ws.rs.core.Context;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import javax.ws.rs.core.SecurityContext;
import java.util.List;

@Path("/users")
@Secured
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class UserResource {

    @Inject
    private UserBean userBean;

    // Lấy danh sách PENDING
    @GET
    @Path("/pending")
    public Response getPendingUsers(@Context SecurityContext securityContext) {
        // Chỉ ADMIN mới được xem
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN)
                           .entity("{\"error\": \"Bạn không có quyền truy cập !\"}").build();
        }
        
        List<User> list = userBean.findPendingUsers();
        return Response.ok(list).build();
    }

    // Duyệt tài khoản
    @PUT
    @Path("/{id}/approve")
    public Response approveUser(@PathParam("id") Long id, @Context SecurityContext securityContext) {
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN)
                           .entity("{\"error\": \"Bạn không có quyền thực hiện !\"}").build();
        }
        
        userBean.updateStatus(id, "APPROVED");
        return Response.ok("{\"message\": \"Đã duyệt tài khoản thành công !\"}").build();
    }

    // Từ chối tài khoản
    @PUT
    @Path("/{id}/reject")
    public Response rejectUser(@PathParam("id") Long id, @Context SecurityContext securityContext) {
        if (!securityContext.isUserInRole("ADMIN")) {
            return Response.status(Response.Status.FORBIDDEN)
                           .entity("{\"error\": \"Bạn không có quyền thực hiện !\"}").build();
        }
        
        userBean.updateStatus(id, "REJECTED");
        return Response.ok("{\"message\": \"Đã từ chối tài khoản !\"}").build();
    }
}
