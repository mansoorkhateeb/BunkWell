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
