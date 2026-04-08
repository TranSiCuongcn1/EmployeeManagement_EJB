package com.employee.api;

import io.jsonwebtoken.Jwts;
import javax.annotation.Priority;
import javax.ws.rs.Priorities;
import javax.ws.rs.container.ContainerRequestContext;
import javax.ws.rs.container.ContainerRequestFilter;
import javax.ws.rs.core.HttpHeaders;
import javax.ws.rs.core.Response;
import javax.ws.rs.ext.Provider;
import java.io.IOException;

@Secured
@Provider
@Priority(Priorities.AUTHENTICATION)
public class JWTFilter implements ContainerRequestFilter {

    private static final String SECRET_KEY = "mySecretKeyForJWTAuthentication";

    @Override
    public void filter(ContainerRequestContext requestContext) throws IOException {
        // Lấy header Authorization: Bearer <token>
        String authHeader = requestContext.getHeaderString(HttpHeaders.AUTHORIZATION);

        if (authHeader == null || !authHeader.startsWith("Bearer ")) {
            requestContext.abortWith(Response.status(Response.Status.UNAUTHORIZED)
                                             .entity("{\"error\": \"Yêu cầu Token xác thực\"}").build());
            return;
        }

        String token = authHeader.substring(7);

        try {
            // Xác thực Token
            io.jsonwebtoken.Claims claims = Jwts.parser().setSigningKey(SECRET_KEY).parseClaimsJws(token).getBody();
            final String username = claims.getSubject();
            final String role = claims.get("role", String.class);

            requestContext.setSecurityContext(new javax.ws.rs.core.SecurityContext() {
                @Override
                public java.security.Principal getUserPrincipal() {
                    return () -> username;
                }
                @Override
                public boolean isUserInRole(String r) {
                    return r.equals(role);
                }
                @Override
                public boolean isSecure() {
                    return false;
                }
                @Override
                public String getAuthenticationScheme() {
                    return "Bearer";
                }
            });
            
        } catch (Exception e) {
            requestContext.abortWith(Response.status(Response.Status.UNAUTHORIZED)
                                             .entity("{\"error\": \"Token không hợp lệ hoặc đã hết hạn\"}").build());
        }
    }
}
