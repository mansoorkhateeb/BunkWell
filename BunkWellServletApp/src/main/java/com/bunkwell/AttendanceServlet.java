package com.bunkwell;

import java.io.IOException;
import java.net.URLDecoder;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.util.HashMap;
import java.util.Map;
import javax.servlet.ServletException;
import javax.servlet.http.Cookie;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

public class AttendanceServlet extends HttpServlet {
    private static final int COOKIE_MAX_AGE_SECONDS = 30 * 24 * 60 * 60;
    private double defaultTarget = 75.0;

    @Override
    public void init() throws ServletException {
        String configuredTarget = getServletConfig().getInitParameter("defaultTarget");
        if (configuredTarget != null && !configuredTarget.trim().isEmpty()) {
            try {
                double parsedTarget = Double.parseDouble(configuredTarget.trim());
                if (Double.isNaN(parsedTarget) || Double.isInfinite(parsedTarget)
                        || parsedTarget < 1 || parsedTarget >= 100) {
                    throw new ServletException("defaultTarget must be at least 1 and less than 100.");
                }
                defaultTarget = parsedTarget;
            } catch (NumberFormatException ex) {
                throw new ServletException("defaultTarget must be a number.", ex);
            }
        }
        System.out.println("BunkWell AttendanceServlet initialized; defaultTarget=" + defaultTarget);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) throws IOException {
        System.out.println("BunkWell AttendanceServlet handling GET.");
        response.setContentType("text/html;charset=UTF-8");
        response.setStatus(HttpServletResponse.SC_OK);

        Map<String, String> savedCookies = new HashMap<String, String>();
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            for (Cookie cookie : cookies) {
                if (isKnownCookie(cookie.getName())) {
                    savedCookies.put(cookie.getName(), decodeCookie(cookie.getValue()));
                }
            }
        }

        StringBuilder html = pageStart("Saved Attendance Cookies");
        html.append("<h1>Check Saved Attendance Cookie</h1>");
        html.append("<p>Cookies are stored in this browser after a successful calculation.</p><dl>");
        appendCookie(html, savedCookies, "studentName", "Student name");
        appendCookie(html, savedCookies, "lastSubject", "Last subject");
        appendCookie(html, savedCookies, "targetPercent", "Target attendance");
        html.append("</dl><a href=\"").append(escapeHtml(request.getContextPath()))
            .append("/\">Back to calculator</a>");
        appendRequestDetails(html, request, response);
        html.append("</body></html>");
        response.getWriter().write(html.toString());
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) throws IOException {
        System.out.println("BunkWell AttendanceServlet handling POST.");
        request.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType("text/html;charset=UTF-8");
        response.setStatus(HttpServletResponse.SC_OK);

        try {
            String studentName = requiredText(request, "studentName", 80);
            String subjectName = requiredText(request, "subjectName", 100);
            int attended = Integer.parseInt(requiredText(request, "attended", 12));
            int total = Integer.parseInt(requiredText(request, "total", 12));
            String targetInput = request.getParameter("targetPercent");
            double targetPercent = targetInput == null || targetInput.trim().isEmpty()
                ? defaultTarget : Double.parseDouble(targetInput.trim());

            if (total <= 0 || attended < 0 || attended > total) {
                throw new IllegalArgumentException("Total classes must be positive and attended classes must be between zero and total.");
            }
            if (Double.isNaN(targetPercent) || Double.isInfinite(targetPercent)
                    || targetPercent < 1 || targetPercent >= 100) {
                throw new IllegalArgumentException("Target attendance must be at least 1% and less than 100%.");
            }

            double target = targetPercent / 100.0;
            double currentPercent = attended * 100.0 / total;
            long classesNeeded = currentPercent >= targetPercent
                ? 0L : (long) Math.ceil((target * total - attended) / (1.0 - target));
            long safeBunks = currentPercent < targetPercent
                ? 0L : (long) Math.floor(attended / target - total);

            addCookie(response, request, "studentName", studentName);
            addCookie(response, request, "lastSubject", subjectName);
            addCookie(response, request, "targetPercent", formatNumber(targetPercent));

            StringBuilder html = pageStart("Attendance result");
            html.append("<h1>Attendance result</h1><dl>");
            appendDefinition(html, "Student", studentName);
            appendDefinition(html, "Subject", subjectName);
            appendDefinition(html, "Classes attended", Integer.toString(attended));
            appendDefinition(html, "Total classes conducted", Integer.toString(total));
            appendDefinition(html, "Current attendance", String.format("%.2f%%", currentPercent));
            appendDefinition(html, "Target attendance", formatNumber(targetPercent) + "%");
            appendDefinition(html, "Consecutive classes to attend", Long.toString(classesNeeded));
            appendDefinition(html, "Safe bunks available", Long.toString(safeBunks));
            html.append("</dl><p><a href=\"").append(escapeHtml(request.getContextPath()))
                .append("/\">Calculate another subject</a> · <a href=\"")
                .append(escapeHtml(request.getContextPath()))
                .append("/attendance\">Check saved attendance cookie</a></p>");
            appendRequestDetails(html, request, response);
            html.append("</body></html>");
            response.getWriter().write(html.toString());
        } catch (IllegalArgumentException ex) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            StringBuilder html = pageStart("Invalid attendance input");
            html.append("<h1>Unable to calculate attendance</h1><p class=\"error\">")
                .append(escapeHtml(ex.getMessage())).append("</p><p><a href=\"")
                .append(escapeHtml(request.getContextPath()))
                .append("/\">Return to the calculator</a></p>");
            appendRequestDetails(html, request, response);
            html.append("</body></html>");
            response.getWriter().write(html.toString());
        }
    }

    @Override
    public void destroy() {
        System.out.println("BunkWell AttendanceServlet destroyed.");
        super.destroy();
    }

    private static String requiredText(HttpServletRequest request, String name, int maxLength) {
        String value = request.getParameter(name);
        if (value == null || value.trim().isEmpty()) {
            throw new IllegalArgumentException("Please provide " + name + ".");
        }
        String trimmed = value.trim();
        if (trimmed.length() > maxLength) {
            throw new IllegalArgumentException(name + " is too long.");
        }
        return trimmed;
    }

    private static void addCookie(HttpServletResponse response, HttpServletRequest request,
            String name, String value) throws IOException {
        Cookie cookie = new Cookie(name, URLEncoder.encode(value, StandardCharsets.UTF_8.name()));
        cookie.setMaxAge(COOKIE_MAX_AGE_SECONDS);
        cookie.setPath(request.getContextPath().isEmpty() ? "/" : request.getContextPath());
        cookie.setHttpOnly(true);
        cookie.setSecure(request.isSecure());
        response.addCookie(cookie);
    }

    private static boolean isKnownCookie(String name) {
        return "studentName".equals(name) || "lastSubject".equals(name) || "targetPercent".equals(name);
    }

    private static String decodeCookie(String value) {
        try {
            return URLDecoder.decode(value, StandardCharsets.UTF_8.name());
        } catch (IOException ex) {
            return value;
        }
    }

    private static String formatNumber(double value) {
        if (value == Math.rint(value)) {
            return Long.toString((long) value);
        }
        return Double.toString(value);
    }

    private static StringBuilder pageStart(String title) {
        return new StringBuilder("<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">")
            .append("<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">")
            .append("<title>").append(escapeHtml(title)).append(" - BunkWell</title>")
            .append("<style>body{font:16px/1.5 Arial,sans-serif;color:#172033;background:#f3f7fa;margin:0}")
            .append("main{max-width:760px;margin:36px auto;padding:28px;background:#fff;border-radius:10px}")
            .append("h1{color:#183b68}dt{font-weight:bold;margin-top:10px}dd{margin-left:0}")
            .append(".meta{background:#eef6f7;padding:12px}.error{color:#a32222}")
            .append("@media(max-width:800px){main{margin:14px;padding:20px}}</style></head><body><main>");
    }

    private static void appendCookie(StringBuilder html, Map<String, String> cookies, String key, String label) {
        appendDefinition(html, label, cookies.containsKey(key) ? cookies.get(key) : "No saved value");
    }

    private static void appendDefinition(StringBuilder html, String label, String value) {
        html.append("<dt>").append(escapeHtml(label)).append("</dt><dd>")
            .append(escapeHtml(value)).append("</dd>");
    }

    private static void appendRequestDetails(StringBuilder html, HttpServletRequest request,
            HttpServletResponse response) {
        html.append("<section class=\"meta\"><h2>HTTP request and response</h2><dl>");
        appendDefinition(html, "Request method", request.getMethod());
        appendDefinition(html, "User-Agent", request.getHeader("User-Agent") == null
            ? "Not provided" : request.getHeader("User-Agent"));
        appendDefinition(html, "Remote address", request.getRemoteAddr());
        appendDefinition(html, "Response status", Integer.toString(response.getStatus()));
        html.append("</dl></section>");
    }

    private static String escapeHtml(String value) {
        if (value == null) {
            return "";
        }
        return value.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;")
            .replace("\"", "&quot;").replace("'", "&#39;");
    }
}
