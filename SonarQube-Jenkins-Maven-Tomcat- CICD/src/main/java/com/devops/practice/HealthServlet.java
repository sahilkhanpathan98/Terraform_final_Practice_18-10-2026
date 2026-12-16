package com.devops.practice;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/health")
public class HealthServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        response.setContentType("text/html;charset=UTF-8");
        response.getWriter().println(
                "<html><body><h1>Day 78-79 CI/CD is working!</h1>"
                + "<p>GitHub -> Jenkins -> Maven -> SonarQube -> Tomcat</p>"
                + "<p>Application status: RUNNING</p></body></html>");
    }
}
