<div align="center">

# 🎓 BunkWell

### Know exactly how many classes you can skip — and how many you can't.

A student attendance & bunk calculator built with classic **Java Servlets** and **JSP**.

![Java](https://img.shields.io/badge/Java-8%2B-ED8B00?style=for-the-badge&logo=openjdk&logoColor=white)
![Servlet](https://img.shields.io/badge/Servlet-4.0-007396?style=for-the-badge&logo=java&logoColor=white)
![JSP](https://img.shields.io/badge/JSP-2.3-5382A1?style=for-the-badge)
![Maven](https://img.shields.io/badge/Maven-3.6%2B-C71A36?style=for-the-badge&logo=apachemaven&logoColor=white)
![Tomcat](https://img.shields.io/badge/Tomcat-9.x-F8DC75?style=for-the-badge&logo=apachetomcat&logoColor=black)

</div>

---

## ✨ Overview

Every semester the same question comes up: *"Can I skip tomorrow's lecture and still stay above 75%?"*
**BunkWell** answers it. Enter your attended and total classes plus a target percentage, and it tells you:

- 📊 **Current attendance** to two decimal places
- 📈 **Classes you must attend in a row** to climb back to the target
- 😎 **Safe bunks** — how many classes you can miss and still stay at or above the target

The project ships as **two independent web applications**, each showing a different side of the Java web stack.

| App | Technology | What it does |
|---|---|---|
| **BunkWellServletApp** | `HttpServlet` + HTML form | Single-subject calculator that remembers you with **cookies** |
| **BunkWellJspApp** | JSP + `HttpSession` | Multi-subject **watchlist** that tracks every course in one table |

---

## 📸 Screenshots

### 📋 JSP App — Multi-Subject Watchlist

<p align="center">
  <img src="docs/screenshots/jsp-watchlist.png" alt="Multi-subject watchlist showing attendance, classes to attend and safe bunks for four subjects" width="850">
</p>

### 🧮 Servlet App — Attendance Calculator

<table>
  <tr>
    <td align="center" width="50%">
      <img src="docs/screenshots/servlet-calculator.png" alt="Attendance calculator form">
      <br><b>Enter your attendance</b>
    </td>
    <td align="center" width="50%">
      <img src="docs/screenshots/servlet-result.png" alt="Attendance result page">
      <br><b>Get your result</b>
    </td>
  </tr>
  <tr>
    <td align="center" colspan="2">
      <img src="docs/screenshots/servlet-cookies.png" alt="Saved attendance cookie page" width="60%">
      <br><b>Saved cookies remember you</b>
    </td>
  </tr>
</table>

---

## 🚀 Features

### 🧮 Servlet App — Attendance Calculator
- Full servlet lifecycle: `init()` → `doGet()` / `doPost()` → `destroy()`
- Default target read from a `web.xml` **init-param** (`defaultTarget = 75`)
- Saves student name, last subject and target in **HttpOnly cookies** (30-day lifetime)
- `GET /attendance` shows the values saved in your browser's cookies
- Server-side validation with friendly `400 Bad Request` error pages
- Shows the HTTP request and response details (method, User-Agent, remote address, status)
- All output is HTML-escaped to prevent XSS

### 📋 JSP App — Multi-Subject Watchlist
- Add, remove and clear subjects; data lives in the user's **HTTP session**
- Live table of attendance %, classes to attend and safe bunks for every subject
- Reusable header via `<jsp:include>` (`header.jspf`)
- Demonstrates **every JSP implicit object**: `request`, `response`, `session`, `application`, `config`, `pageContext`, `out`
- Application-wide visit counter (thread-safe `AtomicInteger`)
- Responsive layout for desktop and mobile

---

## 🧠 The Math

Let **A** = classes attended, **T** = total classes, **p** = target as a fraction (e.g. 0.75).

| Metric | Formula |
|---|---|
| Current attendance | `A / T × 100` |
| Classes needed (when below target) | `⌈ (p·T − A) / (1 − p) ⌉` |
| Safe bunks (when at/above target) | `⌊ A / p − T ⌋` |

> **Example:** 30 attended out of 45 → **66.67%**. To reach 75% you need **15** consecutive classes.
> 40 attended out of 48 → **83.33%**. You can safely bunk **5** classes.

**Input rules:** total > 0 · 0 ≤ attended ≤ total · target between 1% and 99%.
The "classes needed" figure assumes you attend every future class. Safe bunks are 0 while you are below target.

---

## 🗂️ Project Structure

```text
BunkWell/
├── BunkWellServletApp/                 # Program 1 — Servlet + cookies
│   ├── pom.xml
│   └── src/main/
│       ├── java/com/bunkwell/
│       │   └── AttendanceServlet.java
│       └── webapp/
│           ├── index.html
│           └── WEB-INF/web.xml
├── BunkWellJspApp/                     # Program 2 — JSP + session
│   ├── pom.xml
│   └── src/main/webapp/
│       ├── watchlist.jsp
│       ├── header.jspf
│       └── WEB-INF/web.xml
├── docs/screenshots/                   # README screenshots
├── code.md                             # Full source listing
└── README.md
```

---

## 🛠️ Getting Started

### Prerequisites

| Tool | Version |
|---|---|
| JDK | 8 or newer |
| Apache Maven | 3.6 or newer |
| Apache Tomcat | 9.x (uses `javax.servlet`; Tomcat 10+ is **not** compatible) |

### 1️⃣ Clone

```bash
git clone https://github.com/mansoorkhateeb/BunkWell.git
cd BunkWell
```

### 2️⃣ Build

```bash
mvn -f BunkWellServletApp/pom.xml clean package
mvn -f BunkWellJspApp/pom.xml clean package
```

The WAR files are written to each module's `target/` folder.

### 3️⃣ Deploy to Tomcat

```powershell
Copy-Item .\BunkWellServletApp\target\BunkWellServletApp.war C:\apache-tomcat-9\webapps\
Copy-Item .\BunkWellJspApp\target\BunkWellJspApp.war        C:\apache-tomcat-9\webapps\
C:\apache-tomcat-9\bin\startup.bat
```

### 4️⃣ Open in your browser

| App | URL |
|---|---|
| 🧮 Servlet calculator | http://localhost:8080/BunkWellServletApp/ |
| 🍪 Saved cookies | http://localhost:8080/BunkWellServletApp/attendance |
| 📋 JSP watchlist | http://localhost:8080/BunkWellJspApp/ |

Stop the server with `C:\apache-tomcat-9\bin\shutdown.bat`.

<details>
<summary><b>🪟 Setting up Maven on Windows (click to expand)</b></summary>

1. Install a JDK and check that `java -version` works.
2. Download the **Binary zip archive** from the [Apache Maven download page](https://maven.apache.org/download.cgi) and extract it, e.g. to `C:\apache-maven`.
3. Open **Edit the system environment variables → Environment Variables** and add a user variable `MAVEN_HOME` pointing to the extracted folder.
4. Add `%MAVEN_HOME%\bin` to your user `Path`.
5. Open a new terminal and check both tools:
   ```text
   java -version
   mvn -version
   ```

</details>

<details>
<summary><b>🐱 Setting up Tomcat 9 on Windows (click to expand)</b></summary>

1. Download the **Tomcat 9 Windows zip** from the [Tomcat 9 downloads page](https://tomcat.apache.org/download-90.cgi).
2. Extract it, e.g. to `C:\apache-tomcat-9`.
3. Copy the WAR files into `webapps\` and run `bin\startup.bat`.

> Apache HTTP Server (`httpd`) on its own **cannot** run WAR files. You need Tomcat.

</details>

<details>
<summary><b>🩺 Troubleshooting (click to expand)</b></summary>

- **404 Not Found:** the WAR didn't deploy or the URL is misspelled. Check `webapps\` for the expanded folder.
- **Port 8080 in use:** stop the other process or change the port in `conf\server.xml`.
- **Errors on startup:** look in `C:\apache-tomcat-9\logs\` (especially the `catalina` logs).
- **Changes not showing:** stop Tomcat, replace the WAR, then start it again.

</details>

---

## 🔌 Endpoints

| Method | Path | App | Description |
|---|---|---|---|
| `GET` | `/` | Servlet | Calculator form (`index.html`) |
| `POST` | `/attendance` | Servlet | Calculates the result and sets cookies |
| `GET` | `/attendance` | Servlet | Shows the saved cookie values |
| `GET` | `/watchlist.jsp` | JSP | Shows the session watchlist |
| `POST` | `/watchlist.jsp?action=add\|remove\|clear` | JSP | Changes the watchlist |

---

## 📚 Documentation

- 💻 [**code.md**](code.md) — complete source and configuration listing for both modules.

---

## 🧩 Concepts Covered

`Servlet lifecycle` · `ServletConfig init-params` · `HttpServletRequest / Response` · `Cookies` · `HttpSession` · `JSP declarations, scriptlets & expressions` · `JSP implicit objects` · `jsp:include` · `web.xml deployment descriptor` · `WAR packaging with Maven`

---

<div align="center">

Made with ☕ and a little too many skipped lectures.

⭐ If BunkWell saved your attendance, consider giving it a star!

</div>
