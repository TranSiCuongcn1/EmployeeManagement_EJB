package com.employee.api;

import com.employee.ejb.UserBean;
import com.employee.entity.User;
import com.employee.entity.UserCredentials;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.SignatureAlgorithm;
import javax.inject.Inject;
import javax.ws.rs.*;
import javax.ws.rs.core.MediaType;
import javax.ws.rs.core.Response;
import java.util.Date;
import java.util.HashMap;
import java.util.Map;



@Path("/auth")
@Produces(MediaType.APPLICATION_JSON)
@Consumes(MediaType.APPLICATION_JSON)
public class AuthResource {

    @Inject
    private UserBean userBean;

    private static final String SECRET_KEY = "mySecretKeyForJWTAuthentication";

    @POST
    @Path("/login")
    public Response login(UserCredentials credentials) {
        if (credentials == null || credentials.getUsername() == null) {
            return Response.status(Response.Status.BAD_REQUEST)
                           .entity("{\"error\": \"Dữ liệu đăng nhập trống\"}").build();
        }

        String username = credentials.getUsername();
        String password = credentials.getPassword();

        User user = userBean.authenticate(username, password);
        if (user == null) {
            return Response.status(Response.Status.UNAUTHORIZED)
                           .entity("{\"error\": \"Tài khoản hoặc mật khẩu không đúng\"}").build();
        }

        if ("PENDING".equals(user.getStatus())) {
            return Response.status(Response.Status.UNAUTHORIZED)
                           .entity("{\"error\": \"Tài khoản đang chờ Admin phê duyệt\"}").build();
        } else if ("REJECTED".equals(user.getStatus())) {
            return Response.status(Response.Status.UNAUTHORIZED)
                           .entity("{\"error\": \"Tài khoản đã bị từ chối phê duyệt\"}").build();
        }

        String token = Jwts.builder()
                .setSubject(username)
                .claim("role", user.getRole())
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + 3600000))
                .signWith(SignatureAlgorithm.HS256, SECRET_KEY)
                .compact();

        Map<String, String> response = new HashMap<>();
        response.put("token", token);
        response.put("username", username);
        response.put("role", user.getRole());

        return Response.ok(response).build();
    }

    @POST
    @Path("/register")
    public Response register(UserCredentials credentials) {
        try {
            if (credentials == null || credentials.getUsername() == null) {
                return Response.status(Response.Status.BAD_REQUEST)
                               .entity("{\"error\": \"Dữ liệu đăng ký không hợp lệ\"}").build();
            }

            if (userBean.findByUsername(credentials.getUsername()) != null) {
                return Response.status(Response.Status.BAD_REQUEST)
                               .entity("{\"error\": \"Tên đăng nhập đã tồn tại\"}").build();
            }
            
            User newUser = new User();
            newUser.setUsername(credentials.getUsername());
            newUser.setPassword(credentials.getPassword());
            newUser.setRole(credentials.getRole() != null ? credentials.getRole() : "USER");
            
            userBean.save(newUser);
            return Response.status(Response.Status.CREATED).build();
        } catch (Exception e) {
            // Đây là nơi sẽ ghi log lỗi thực sự xuống server log
            System.err.println("LỖI ĐĂNG KÝ: " + e.getMessage());
            e.printStackTrace();
            return Response.status(Response.Status.INTERNAL_SERVER_ERROR)
                           .entity("{\"error\": \"Lỗi hệ thống: " + e.getLocalizedMessage() + "\"}").build();
        }
    }
}
