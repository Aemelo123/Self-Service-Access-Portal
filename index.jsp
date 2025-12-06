<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    // Initialize shared data stores
    if (application.getAttribute("requests") == null) {
        application.setAttribute("requests", new ArrayList<Map<String,Object>>());
    }
    if (application.getAttribute("audit") == null) {
        application.setAttribute("audit", new ArrayList<Map<String,Object>>());
    }
    if (application.getAttribute("deprov") == null) {
        ArrayList<Map<String,Object>> tasks = new ArrayList<>();
        
        Map<String,Object> t1 = new HashMap<>();
        t1.put("user", "Robert Brown"); t1.put("app", "HRA POS"); t1.put("reason", "90+ days inactive");
        t1.put("status", "PENDING"); t1.put("retries", 0); t1.put("onLeave", false);
        tasks.add(t1);
        
        Map<String,Object> t2 = new HashMap<>();
        t2.put("user", "Emily Davis"); t2.put("app", "CARES DB"); t2.put("reason", "Terminated");
        t2.put("status", "PENDING"); t2.put("retries", 0); t2.put("onLeave", false);
        tasks.add(t2);
        
        Map<String,Object> t3 = new HashMap<>();
        t3.put("user", "Michael Lee"); t3.put("app", "Employee Portal"); t3.put("reason", "90+ days inactive");
        t3.put("status", "PENDING"); t3.put("retries", 0); t3.put("onLeave", true);
        tasks.add(t3);
        
        application.setAttribute("deprov", tasks);
    }
    
    String user = request.getParameter("user");
    if (user != null) session.setAttribute("user", user);
    String currentUser = (String) session.getAttribute("user");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Access Request Portal - NYC DSS</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f0f0f0; }
        .header { background: #003366; color: white; padding: 20px; text-align: center; }
        .header h1 { margin: 0; }
        .container { max-width: 800px; margin: 30px auto; padding: 0 20px; }
        .login-box { background: white; padding: 30px; border-radius: 8px; text-align: center; margin-bottom: 20px; }
        .nav-cards { display: grid; grid-template-columns: repeat(auto-fit, minmax(200px, 1fr)); gap: 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; text-align: center; }
        .card h3 { color: #003366; margin-top: 0; }
        .card a { display: inline-block; margin-top: 10px; padding: 10px 20px; background: #003366; color: white; text-decoration: none; border-radius: 4px; }
        .card a:hover { background: #004488; }
        select { padding: 10px; font-size: 16px; margin: 10px; }
        button { padding: 10px 20px; background: #003366; color: white; border: none; border-radius: 4px; cursor: pointer; }
        .user-info { background: #e0f0e0; padding: 10px; border-radius: 4px; margin-top: 15px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🏛️ Self-Service Access Request Portal</h1>
        <p>NYC Department of Social Services - EAMO</p>
    </div>
    
    <div class="container">
        <div class="login-box">
            <h2>Select User</h2>
            <form method="get">
                <select name="user">
                    <option value="">-- Choose --</option>
                    <option value="John Smith" <%= "John Smith".equals(currentUser) ? "selected" : "" %>>John Smith (Requester)</option>
                    <option value="Jane Doe" <%= "Jane Doe".equals(currentUser) ? "selected" : "" %>>Jane Doe (Requester)</option>
                    <option value="Mike Johnson" <%= "Mike Johnson".equals(currentUser) ? "selected" : "" %>>Mike Johnson (Approver)</option>
                    <option value="Sarah Wilson" <%= "Sarah Wilson".equals(currentUser) ? "selected" : "" %>>Sarah Wilson (Technician)</option>
                </select>
                <button type="submit">Login</button>
            </form>
            <% if (currentUser != null) { %>
                <div class="user-info">Logged in as: <strong><%= currentUser %></strong></div>
            <% } %>
        </div>
        
        <div class="nav-cards">
            <div class="card">
                <h3>📝 Submit Request</h3>
                <p>Request access with duplicate detection</p>
                <a href="submit.jsp">Open</a>
            </div>
            
            <div class="card">
                <h3>✅ Approvals</h3>
                <p>Approve/reject with separation of duties</p>
                <a href="approve.jsp">Open</a>
            </div>
            
            <div class="card">
                <h3>🔄 Deprovisioning</h3>
                <p>Queue with retry logic</p>
                <a href="deprovision.jsp">Open</a>
            </div>
            
            <div class="card">
                <h3>📋 Audit Log</h3>
                <p>View all system events</p>
                <a href="audit.jsp">Open</a>
            </div>
        </div>
    </div>
</body>
</html>
