# BunkWell – Project Code Listing

This appendix contains the complete source and configuration files for both standalone applications.

## Project directory structure

```text
javaproject/
├── README.md
├── code.md
├── BunkWellServletApp/
│   ├── pom.xml
│   └── src/
│       └── main/
│           ├── java/
│           │   └── com/
│           │       └── bunkwell/
│           │           └── AttendanceServlet.java
│           └── webapp/
│               ├── index.html
│               └── WEB-INF/
│                   └── web.xml
└── BunkWellJspApp/
    ├── pom.xml
    └── src/
        └── main/
            └── webapp/
                ├── header.jspf
                ├── watchlist.jsp
                └── WEB-INF/
                    └── web.xml
```

Maven creates each module's `target/` build directory when it is packaged; it is not part of the source tree.

## Program 1 — BunkWellServletApp

### `BunkWellServletApp/pom.xml`

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>
  <groupId>edu.bunkwell</groupId>
  <artifactId>BunkWellServletApp</artifactId>
  <version>1.0.0</version>
  <packaging>war</packaging>
  <name>BunkWell Attendance Calculator - Servlet</name>
  <properties>
    <maven.compiler.source>8</maven.compiler.source>
    <maven.compiler.target>8</maven.compiler.target>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>
  <dependencies>
    <dependency>
      <groupId>javax.servlet</groupId>
      <artifactId>javax.servlet-api</artifactId>
      <version>4.0.1</version>
      <scope>provided</scope>
    </dependency>
  </dependencies>
  <build>
    <finalName>BunkWellServletApp</finalName>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>3.11.0</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-war-plugin</artifactId>
        <version>3.4.0</version>
        <configuration>
          <failOnMissingWebXml>true</failOnMissingWebXml>
        </configuration>
      </plugin>
    </plugins>
  </build>
</project>
```

### `BunkWellServletApp/src/main/webapp/index.html`

```html
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>BunkWell Attendance Calculator</title>
  <style>
    body { background: #f3f7fa; color: #172033; font: 16px/1.5 Arial, sans-serif; margin: 0; }
    main { background: white; border-radius: 12px; box-shadow: 0 8px 26px #183b681a; margin: 40px auto; max-width: 680px; padding: 30px; }
    h1 { color: #183b68; margin-top: 0; }
    .grid { display: grid; gap: 16px; grid-template-columns: repeat(2, minmax(0, 1fr)); }
    label { display: block; font-weight: 600; }
    input { box-sizing: border-box; border: 1px solid #aeb9c5; border-radius: 5px; display: block; font: inherit; margin-top: 5px; padding: 9px; width: 100%; }
    button, .link { background: #176b78; border: 0; border-radius: 5px; color: #fff; cursor: pointer; display: inline-block; font: inherit; margin-top: 18px; padding: 10px 16px; text-decoration: none; }
    .hint { color: #536477; font-size: 14px; }
    @media (max-width: 560px) { main { margin: 16px; padding: 22px; } .grid { grid-template-columns: 1fr; } }
  </style>
</head>
<body>
  <main>
    <h1>BunkWell</h1>
    <p>Check your attendance, upcoming classes needed, and safe bunks for one subject.</p>
    <form action="attendance" method="post">
      <div class="grid">
        <label>Student name
          <input name="studentName" type="text" maxlength="80" autocomplete="name" required>
        </label>
        <label>Subject name
          <input name="subjectName" type="text" maxlength="100" required>
        </label>
        <label>Classes attended
          <input name="attended" type="number" min="0" step="1" required>
        </label>
        <label>Total classes conducted
          <input name="total" type="number" min="1" step="1" required>
        </label>
        <label>Target attendance (%)
          <input name="targetPercent" type="number" min="1" max="99" step="0.01" value="75" required>
        </label>
      </div>
      <p class="hint">Enter a target between 1% and 99%. You can view saved attendance cookies after submitting.</p>
      <button type="submit">Calculate attendance</button>
      <a class="link" href="attendance">Check saved attendance cookie</a>
    </form>
  </main>
</body>
</html>
```

### `BunkWellServletApp/src/main/webapp/WEB-INF/web.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="http://xmlns.jcp.org/xml/ns/javaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee http://xmlns.jcp.org/xml/ns/javaee/web-app_4_0.xsd"
         version="4.0">
  <display-name>BunkWell Attendance Calculator</display-name>
  <servlet>
    <servlet-name>AttendanceServlet</servlet-name>
    <servlet-class>com.bunkwell.AttendanceServlet</servlet-class>
    <init-param>
      <param-name>defaultTarget</param-name>
      <param-value>75</param-value>
    </init-param>
  </servlet>
  <servlet-mapping>
    <servlet-name>AttendanceServlet</servlet-name>
    <url-pattern>/attendance</url-pattern>
  </servlet-mapping>
  <welcome-file-list>
    <welcome-file>index.html</welcome-file>
  </welcome-file-list>
</web-app>
```

### `BunkWellServletApp/src/main/java/com/bunkwell/AttendanceServlet.java`

```java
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
```

## Program 2 — BunkWellJspApp

### `BunkWellJspApp/pom.xml`

```xml
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
  <modelVersion>4.0.0</modelVersion>
  <groupId>edu.bunkwell</groupId>
  <artifactId>BunkWellJspApp</artifactId>
  <version>1.0.0</version>
  <packaging>war</packaging>
  <name>BunkWell Multi-Subject Watchlist - JSP</name>
  <properties>
    <maven.compiler.source>8</maven.compiler.source>
    <maven.compiler.target>8</maven.compiler.target>
    <project.build.sourceEncoding>UTF-8</project.build.sourceEncoding>
  </properties>
  <dependencies>
    <dependency>
      <groupId>javax.servlet</groupId>
      <artifactId>javax.servlet-api</artifactId>
      <version>4.0.1</version>
      <scope>provided</scope>
    </dependency>
    <dependency>
      <groupId>javax.servlet.jsp</groupId>
      <artifactId>javax.servlet.jsp-api</artifactId>
      <version>2.3.3</version>
      <scope>provided</scope>
    </dependency>
  </dependencies>
  <build>
    <finalName>BunkWellJspApp</finalName>
    <plugins>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-compiler-plugin</artifactId>
        <version>3.11.0</version>
      </plugin>
      <plugin>
        <groupId>org.apache.maven.plugins</groupId>
        <artifactId>maven-war-plugin</artifactId>
        <version>3.4.0</version>
        <configuration>
          <failOnMissingWebXml>true</failOnMissingWebXml>
        </configuration>
      </plugin>
    </plugins>
  </build>
</project>
```

### `BunkWellJspApp/src/main/webapp/WEB-INF/web.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="http://xmlns.jcp.org/xml/ns/javaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee http://xmlns.jcp.org/xml/ns/javaee/web-app_4_0.xsd"
         version="4.0">
  <display-name>BunkWell Multi-Subject Watchlist</display-name>
  <servlet>
    <servlet-name>BunkWellWatchlist</servlet-name>
    <jsp-file>/watchlist.jsp</jsp-file>
    <init-param>
      <param-name>pageLabel</param-name>
      <param-value>BunkWell JSP Watchlist</param-value>
    </init-param>
  </servlet>
  <servlet-mapping>
    <servlet-name>BunkWellWatchlist</servlet-name>
    <url-pattern>/watchlist.jsp</url-pattern>
  </servlet-mapping>
  <welcome-file-list>
    <welcome-file>watchlist.jsp</welcome-file>
  </welcome-file-list>
  <session-config>
    <session-timeout>30</session-timeout>
  </session-config>
</web-app>
```

### `BunkWellJspApp/src/main/webapp/header.jspf`

```jsp
<header class="site-header">
  <div>
    <p class="eyebrow">BunkWell · Unit-5 JSP</p>
    <h1>Multi-Subject Watchlist</h1>
    <p>Track attendance and plan your next classes across subjects.</p>
  </div>
  <span class="session-badge">Session-backed</span>
</header>
```

### `BunkWellJspApp/src/main/webapp/watchlist.jsp`

```jsp
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"
    import="java.util.LinkedHashMap,java.util.Map,java.util.UUID,java.util.concurrent.atomic.AtomicInteger" %>
<%!
    private static final AtomicInteger VISIT_COUNT = new AtomicInteger();

    private static final class SubjectEntry {
        private final String id;
        private final String name;
        private final int attended;
        private final int total;
        private final double targetPercent;

        private SubjectEntry(String id, String name, int attended, int total, double targetPercent) {
            this.id = id;
            this.name = name;
            this.attended = attended;
            this.total = total;
            this.targetPercent = targetPercent;
        }

        private double attendancePercent() {
            return attended * 100.0 / total;
        }

        private long classesNeeded() {
            double target = targetPercent / 100.0;
            return attendancePercent() >= targetPercent ? 0L
                : (long) Math.ceil((target * total - attended) / (1.0 - target));
        }

        private long safeBunks() {
            if (attendancePercent() < targetPercent) {
                return 0L;
            }
            return (long) Math.floor(attended / (targetPercent / 100.0) - total);
        }
    }

    private static String escapeHtml(Object value) {
        if (value == null) {
            return "";
        }
        return String.valueOf(value).replace("&", "&amp;").replace("<", "&lt;")
            .replace(">", "&gt;").replace("\"", "&quot;").replace("'", "&#39;");
    }

    private static String formatNumber(double value) {
        return value == Math.rint(value) ? Long.toString((long) value) : Double.toString(value);
    }
%>
<%
    request.setCharacterEncoding("UTF-8");
    response.setContentType("text/html;charset=UTF-8");
    response.setStatus(HttpServletResponse.SC_OK);
    int pageVisits = VISIT_COUNT.incrementAndGet();
    String message = "";
    String action = request.getParameter("action");
    Object savedWatchlist = session.getAttribute("watchlist");
    Map<String, SubjectEntry> watchlist = savedWatchlist == null
        ? new LinkedHashMap<String, SubjectEntry>()
        : (Map<String, SubjectEntry>) savedWatchlist;

    if ("add".equals(action)) {
        try {
            String subjectName = request.getParameter("subjectName");
            String attendedValue = request.getParameter("attended");
            String totalValue = request.getParameter("total");
            String targetValue = request.getParameter("targetPercent");
            if (subjectName == null || subjectName.trim().isEmpty() || subjectName.trim().length() > 100) {
                throw new IllegalArgumentException("Enter a subject name of up to 100 characters.");
            }
            int attended = Integer.parseInt(attendedValue);
            int total = Integer.parseInt(totalValue);
            double targetPercent = Double.parseDouble(targetValue);
            if (total <= 0 || attended < 0 || attended > total) {
                throw new IllegalArgumentException("Total must be positive and attended must be between zero and total.");
            }
            if (Double.isNaN(targetPercent) || Double.isInfinite(targetPercent)
                    || targetPercent < 1 || targetPercent >= 100) {
                throw new IllegalArgumentException("Target must be at least 1% and less than 100%.");
            }
            SubjectEntry entry = new SubjectEntry(UUID.randomUUID().toString(),
                subjectName.trim(), attended, total, targetPercent);
            watchlist.put(entry.id, entry);
            session.setAttribute("watchlist", watchlist);
            message = "Subject added to this session.";
        } catch (NumberFormatException ex) {
            message = "Enter whole numbers for classes and a valid target percentage.";
        } catch (IllegalArgumentException ex) {
            message = ex.getMessage();
        }
    } else if ("remove".equals(action)) {
        String removeId = request.getParameter("id");
        if (removeId != null && watchlist.remove(removeId) != null) {
            if (watchlist.isEmpty()) {
                session.removeAttribute("watchlist");
            } else {
                session.setAttribute("watchlist", watchlist);
            }
            message = "Subject removed.";
        }
    } else if ("clear".equals(action)) {
        session.removeAttribute("watchlist");
        watchlist.clear();
        message = "Watchlist cleared for this session.";
    }
%>
<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>BunkWell Multi-Subject Watchlist</title>
  <style>
    * { box-sizing: border-box; }
    body { background: #f3f7fa; color: #172033; font: 15px/1.5 Arial, sans-serif; margin: 0; }
    main { margin: 30px auto; max-width: 1050px; padding: 20px; }
    .panel, .site-header { background: #fff; border-radius: 12px; box-shadow: 0 8px 26px #183b681a; padding: 24px; }
    .site-header { align-items: center; display: flex; justify-content: space-between; margin-bottom: 20px; }
    .site-header h1 { color: #183b68; margin: 0; }
    .site-header p { margin: 5px 0 0; }
    .eyebrow { color: #176b78; font-size: 12px; font-weight: bold; letter-spacing: .1em; text-transform: uppercase; }
    .session-badge { background: #e5f3f2; border-radius: 20px; color: #176b78; padding: 8px 12px; }
    .panel { margin-bottom: 20px; }
    .form-grid { align-items: end; display: grid; gap: 12px; grid-template-columns: 2fr 1fr 1fr 1fr auto; }
    label { display: block; font-weight: 600; }
    input { border: 1px solid #aeb9c5; border-radius: 5px; display: block; font: inherit; margin-top: 4px; padding: 9px; width: 100%; }
    button { background: #176b78; border: 0; border-radius: 5px; color: white; cursor: pointer; font: inherit; padding: 10px 14px; }
    button.secondary { background: #5b6876; }
    button.danger { background: #a63d42; }
    .notice { background: #eef6f7; border-left: 4px solid #2e7d8f; padding: 10px 14px; }
    .table-wrap { overflow-x: auto; }
    table { border-collapse: collapse; width: 100%; }
    th, td { border-bottom: 1px solid #d5dde5; padding: 11px 9px; text-align: left; white-space: nowrap; }
    th { color: #405168; }
    td form { display: inline; }
    .empty { color: #536477; }
    details { color: #536477; font-size: 13px; }
    footer { color: #536477; font-size: 13px; padding: 4px; }
    @media (max-width: 780px) {
      .form-grid { grid-template-columns: repeat(2, minmax(0, 1fr)); }
      .site-header { align-items: flex-start; gap: 12px; }
    }
    @media (max-width: 480px) { main { margin: 8px auto; padding: 10px; } .form-grid { grid-template-columns: 1fr; } }
  </style>
</head>
<body>
<main>
  <jsp:include page="header.jspf" />
  <section class="panel">
    <h2>Add a subject</h2>
    <% if (!message.isEmpty()) { %><p class="notice"><%= escapeHtml(message) %></p><% } %>
    <form method="post" action="watchlist.jsp">
      <input type="hidden" name="action" value="add">
      <div class="form-grid">
        <label>Subject name
          <input type="text" name="subjectName" maxlength="100" required>
        </label>
        <label>Attended
          <input type="number" name="attended" min="0" step="1" required>
        </label>
        <label>Total classes
          <input type="number" name="total" min="1" step="1" required>
        </label>
        <label>Target %
          <input type="number" name="targetPercent" min="1" max="99" step="0.01" value="75" required>
        </label>
        <button type="submit">Add subject</button>
      </div>
    </form>
  </section>

  <section class="panel">
    <h2>Your session watchlist</h2>
    <% if (watchlist.isEmpty()) { %>
      <p class="empty">No subjects yet. Add one above to begin tracking attendance.</p>
    <% } else { %>
      <div class="table-wrap">
        <table>
          <thead><tr><th>Subject</th><th>Attended / total</th><th>Attendance</th><th>Target</th><th>Classes to attend</th><th>Safe bunks</th><th>Action</th></tr></thead>
          <tbody>
          <% for (SubjectEntry entry : watchlist.values()) { %>
            <tr>
              <td><%= escapeHtml(entry.name) %></td>
              <td><%= entry.attended %> / <%= entry.total %></td>
              <td><%= String.format("%.2f%%", entry.attendancePercent()) %></td>
              <td><%= escapeHtml(formatNumber(entry.targetPercent)) %>%</td>
              <td><%= entry.classesNeeded() %></td>
              <td><%= entry.safeBunks() %></td>
              <td>
                <form method="post" action="watchlist.jsp">
                  <input type="hidden" name="action" value="remove">
                  <input type="hidden" name="id" value="<%= escapeHtml(entry.id) %>">
                  <button class="danger" type="submit">Remove</button>
                </form>
              </td>
            </tr>
          <% } %>
          </tbody>
        </table>
      </div>
      <form method="post" action="watchlist.jsp">
        <input type="hidden" name="action" value="clear">
        <button class="secondary" type="submit">Clear watchlist</button>
      </form>
    <% } %>
  </section>

  <section class="panel">
    <h2>JSP implicit objects in action</h2>
    <details open>
      <summary>Request, response, session, application, config, and pageContext values</summary>
      <ul>
        <li><strong>request:</strong> method <%= escapeHtml(request.getMethod()) %>; URI <%= escapeHtml(request.getRequestURI()) %>; remote address <%= escapeHtml(request.getRemoteAddr()) %>.</li>
        <li><strong>response:</strong> status <%= response.getStatus() %>; character encoding <%= escapeHtml(response.getCharacterEncoding()) %>.</li>
        <li><strong>session:</strong> ID <%= escapeHtml(session.getId()) %>; new session <%= session.isNew() %>; timeout <%= session.getMaxInactiveInterval() %> seconds.</li>
        <li><strong>application:</strong> context path <%= escapeHtml(application.getContextPath()) %>; server <%= escapeHtml(application.getServerInfo()) %>.</li>
        <li><strong>config:</strong> servlet name <%= escapeHtml(config.getServletName()) %>; page label <%= escapeHtml(config.getInitParameter("pageLabel")) %>.</li>
        <li><strong>pageContext:</strong> page class <%= escapeHtml(pageContext.getPage().getClass().getName()) %>; request scope session value <%= escapeHtml(pageContext.getAttribute("watchlist", PageContext.SESSION_SCOPE) == null ? "watchlist stored in HttpSession" : "watchlist available") %>.</li>
      </ul>
    </details>
  </section>
  <footer>
    <% out.write("Application-wide JSP page visits: " + pageVisits + "."); %>
    <br>Each browser session has its own watchlist. The visit counter is shared by this JSP's application classloader.
  </footer>
</main>
</body>
</html>
```

### `BunkWellJspApp/src/main/webapp/WEB-INF/web.xml`

```xml
<?xml version="1.0" encoding="UTF-8"?>
<web-app xmlns="http://xmlns.jcp.org/xml/ns/javaee"
         xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://xmlns.jcp.org/xml/ns/javaee http://xmlns.jcp.org/xml/ns/javaee/web-app_4_0.xsd"
         version="4.0">
  <display-name>BunkWell Multi-Subject Watchlist</display-name>
  <servlet>
    <servlet-name>BunkWellWatchlist</servlet-name>
    <jsp-file>/watchlist.jsp</jsp-file>
    <init-param>
      <param-name>pageLabel</param-name>
      <param-value>BunkWell JSP Watchlist</param-value>
    </init-param>
  </servlet>
  <servlet-mapping>
    <servlet-name>BunkWellWatchlist</servlet-name>
    <url-pattern>/watchlist.jsp</url-pattern>
  </servlet-mapping>
  <welcome-file-list>
    <welcome-file>watchlist.jsp</welcome-file>
  </welcome-file-list>
  <session-config>
    <session-timeout>30</session-timeout>
  </session-config>
</web-app>
```
