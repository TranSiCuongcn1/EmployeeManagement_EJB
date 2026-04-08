package com.employee;

import com.fasterxml.jackson.jaxrs.json.JacksonJaxbJsonProvider;
import com.employee.api.AuthResource;
import com.employee.api.EmployeeResource;
import com.employee.api.CorsFilter;
import com.employee.api.JWTFilter;

import javax.ws.rs.ApplicationPath;
import javax.ws.rs.core.Application;
import java.util.HashMap;
import java.util.HashSet;
import java.util.Map;
import java.util.Set;

@ApplicationPath("/api")
public class EmployeeApp extends Application {
    
    @Override
    public Set<Class<?>> getClasses() {
        Set<Class<?>> classes = new HashSet<>();
        
        // === JSON Provider (thay thế MOXy mặc định) ===
        classes.add(JacksonJaxbJsonProvider.class);
        
        // === REST Resource endpoints ===
        classes.add(AuthResource.class);
        classes.add(EmployeeResource.class);
        classes.add(com.employee.api.UserResource.class);
        
        // === Filters ===
        classes.add(CorsFilter.class);
        classes.add(JWTFilter.class);
        
        return classes;
    }

    @Override
    public Map<String, Object> getProperties() {
        Map<String, Object> props = new HashMap<>();
        // Tắt MOXy JSON mặc định của GlassFish để dùng Jackson
        props.put("jersey.config.server.disableMoxyJson", true);
        return props;
    }
}
