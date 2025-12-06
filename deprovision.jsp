<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    String currentUser = (String) session.getAttribute("user");
    List<Map<String,Object>> deprov = (List<Map<String,Object>>) application.getAttribute("deprov");
    List<Map<String,Object>> audit = (List<Map<String,Object>>) application.getAttribute("audit");
    
    if (deprov == null) deprov = new ArrayList<>();
    if (audit == null) audit = new ArrayList<>();
    
    String message = "";
    String error = "";
    
    if ("POST".equals(request.getMethod())) {
        int idx = Integer.parseInt(request.getParameter("idx"));
        String action = request.getParameter("action");
        Map<String,Object> task = deprov.get(idx);
        
        if ("exempt".equals(action)) {
            task.put("status", "EXEMPTED");
            
            Map<String,Object> evt = new HashMap<>();
            evt.put("action", "DEPROV_EXEMPTED");
            evt.put("actor", currentUser);
            evt.put("details", task.get("user") + " exempted (on leave)");
            evt.put("time", System.currentTimeMillis());
            audit.add(evt);
            
            message = task.get("user") + " exempted from deprovisioning";
            
        } else if ("process".equals(action)) {
            boolean success = Math.random() > 0.25;
            
            if (success) {
                task.put("status", "COMPLETED");
                
                Map<String,Object> evt = new HashMap<>();
                evt.put("action", "DEPROV_COMPLETED");
                evt.put("actor", currentUser);
                evt.put("details", "Access revoked for " + task.get("user") + " from " + task.get("app"));
                evt.put("time", System.currentTimeMillis());
                audit.add(evt);
                
                message = "Access revoked for " + task.get("user");
            } else {
                int retries = (Integer) task.get("retries") + 1;
                task.put("retries", retries);
                
                if (retries >= 3) {
                    task.put("status", "FAILED");
                    error = "Max retries reached - moved to dead letter queue";
                } else {
                    error = "Directory timeout - retry " + retries + "/3";
                }
                
                Map<String,Object> evt = new HashMap<>();
                evt.put("action", "DEPROV_FAILED");
                evt.put("actor", currentUser);
                evt.put("details", "Retry " + retries + "/3 for " + task.get("user"));
                evt.put("time", System.currentTimeMillis());
                audit.add(evt);
            }
        }
    }
    
    // Calculate coverage
    int total = deprov.size();
    int done = 0;
    for (Map<String,Object> t : deprov) {
        String status = (String) t.get("status");
        if ("COMPLETED".equals(status) || "EXEMPTED".equals(status)) done++;
    }
    double coverage = total > 0 ? (done * 100.0 / total) : 0;
%>
<!DOCTYPE html>
<html>
<head>
    <title>Deprovisioning - Portal</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f0f0f0; }
        .header { background: #003366; color: white; padding: 15px 20px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { margin: 0; font-size: 18px; }
        .header a { color: white; }
        .container { max-width: 900px; margin: 30px auto; padding: 0 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; }
        h2 { color: #003366; margin-top: 0; }
        .info { background: #e0f0ff; padding: 10px; border-radius: 4px; margin-bottom: 15px; font-size: 14px; }
        .success { background: #d4edda; color: #155724; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .error { background: #f8d7da; color: #721c24; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .metrics { display: flex; gap: 20px; margin-bottom: 20px; }
        .metric { background: #e9ecef; padding: 15px 25px; border-radius: 8px; text-align: center; }
        .metric strong { font-size: 28px; color: #003366; display: block; }
        .metric.good strong { color: #28a745; }
        .metric.warn strong { color: #ffc107; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #003366; color: white; padding: 12px; text-align: left; }
        td { padding: 12px; border-bottom: 1px solid #ddd; }
        .status { padding: 4px 10px; border-radius: 4px; font-size: 12px; }
        .status.PENDING { background: #fff3cd; }
        .status.COMPLETED, .status.EXEMPTED { background: #d4edda; }
        .status.FAILED { background: #f8d7da; }
        .leave-badge { background: #cce5ff; padding: 2px 8px; border-radius: 4px; font-size: 11px; margin-left: 5px; }
        button { padding: 6px 12px; border: none; border-radius: 4px; cursor: pointer; margin-right: 5px; }
        .btn-process { background: #28a745; color: white; }
        .btn-exempt { background: #ffc107; color: black; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🔄 Deprovisioning Queue</h1>
        <a href="index.jsp">← Back</a>
    </div>
    
    <div class="container">
        <div class="card">
            <h2>Manage Queue</h2>
            
            <div class="info">
                <strong>ASR Target:</strong> ≥95% coverage nightly. Retry logic: 3 attempts before dead letter queue. Leave exemptions prevent accidental lockouts.
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="success"><%= message %></div>
            <% } %>
            
            <% if (!error.isEmpty()) { %>
                <div class="error"><%= error %></div>
            <% } %>
            
            <div class="metrics">
                <div class="metric <%= coverage >= 95 ? "good" : "warn" %>">
                    <strong><%= String.format("%.0f", coverage) %>%</strong>
                    Coverage
                </div>
                <div class="metric">
                    <strong><%= total %></strong>
                    Total
                </div>
                <div class="metric">
                    <strong><%= done %></strong>
                    Completed
                </div>
            </div>
            
            <table>
                <tr>
                    <th>User</th>
                    <th>Application</th>
                    <th>Reason</th>
                    <th>Status</th>
                    <th>Retries</th>
                    <th>Actions</th>
                </tr>
                <% for (int i = 0; i < deprov.size(); i++) { 
                    Map<String,Object> t = deprov.get(i);
                    String status = (String) t.get("status");
                    boolean onLeave = (Boolean) t.get("onLeave");
                %>
                <tr>
                    <td>
                        <%= t.get("user") %>
                        <% if (onLeave) { %><span class="leave-badge">ON LEAVE</span><% } %>
                    </td>
                    <td><%= t.get("app") %></td>
                    <td><%= t.get("reason") %></td>
                    <td><span class="status <%= status %>"><%= status %></span></td>
                    <td><%= t.get("retries") %>/3</td>
                    <td>
                        <% if ("PENDING".equals(status)) { %>
                            <form method="post" style="display:inline">
                                <input type="hidden" name="idx" value="<%= i %>">
                                <button type="submit" name="action" value="process" class="btn-process">Process</button>
                                <% if (onLeave) { %>
                                    <button type="submit" name="action" value="exempt" class="btn-exempt">Exempt</button>
                                <% } %>
                            </form>
                        <% } else { %>
                            -
                        <% } %>
                    </td>
                </tr>
                <% } %>
            </table>
        </div>
    </div>
</body>
</html>
