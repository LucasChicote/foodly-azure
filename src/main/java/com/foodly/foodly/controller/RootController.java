package com.foodly.foodly.controller;

import jakarta.servlet.http.HttpServletResponse;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.io.IOException;

@RestController
public class RootController {

    @GetMapping("/")
    public void redirectToSwagger(HttpServletResponse response) throws IOException {
        // Isso faz com que ao abrir o link da Azure, você seja levado ao Swagger automaticamente
        response.sendRedirect("/swagger-ui/index.html");
    }
}