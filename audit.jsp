<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%@ page import="java.time.*" %>
<%@ page import="java.time.format.*" %>
<%
    List<Map<String,Object>> audit = (List<Map<String,Object>>) application.getAttribute("audit");
    if (audit == null) audit = new ArrayList<>();
    
    DateTimeFormatter fmt = DateTimeFormatter.ofPattern("MM/dd HH:mm:ss");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Audit Log - Portal</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f0f0f0; }
        .header { background: #003366; color: white; padding: 15px 20px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { margin: 0; font-size: 18px; }
        .header a { color: white; }
        .container { max-width: 1000px; margin: 30px auto; padding: 0 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; }
        h2 { color: #003366; margin-top: 0; }
        .info { background: #e0f0ff; padding: 10px; border-radius: 4px; margin-bottom: 15px; font-size: 14px; }
        table { width: 100%; border-collapse: collapse; }
        th { background: #003366; color: white; padding: 12px; text-align: left; }
        td { padding: 10px 12px; border-bottom: 1px solid #ddd; font-size: 14px; }
        tr:hover { background: #f8f8f8; }
        .action { padding: 3px 8px; border-radius: 4px; font-size: 12px; font-weight: bold; }
        .action.submit { background: #d4edda; color: #155724; }
        .action.approve { background: #cce5ff; color: #004085; }
        .action.deprov { background: #fff3cd; color: #856404; }
        .empty { text-align: center; color: #666; padding: 30px; }
        .time { color: #666; font-family: monospace; }
    </style>
</head>
<body>
    <div class="header">
        <h1>📋 Audit Log</h1>
        <a href="index.jsp">← Back</a>
    </div>
    
    <div class="container">
        <div class="card">
            <h2>System Events</h2>
            
            <div class="info">
                <strong>Write-Before-Act Pattern:</strong> All events logged before actions complete. Immutable audit trail.
            </div>
            
            <table>
                <tr>
                    <th>Time</th>
                    <th>Action</th>
                    <th>Actor</th>
                    <th>Details</th>
                </tr>
                <% 
                if (audit.isEmpty()) { 
                %>
                    <tr><td colspan="4" class="empty">No events yet. Submit a request to generate audit entries.</td></tr>
                <%
                } else {
                    for (int i = audit.size() - 1; i >= 0; i--) {
                        Map<String,Object> evt = audit.get(i);
                        String action = (String) evt.get("action");
                        String actionClass = "submit";
                        if (action.contains("APPROVAL")) actionClass = "approve";
                        else if (action.contains("DEPROV")) actionClass = "deprov";
                        
                        long time = (Long) evt.get("time");
                        String timeStr = Instant.ofEpochMilli(time).atZone(ZoneId.systemDefault()).format(fmt);
                %>
                <tr>
                    <td class="time"><%= timeStr %></td>
                    <td><span class="action <%= actionClass %>"><%= action %></span></td>
                    <td><%= evt.get("actor") %></td>
                    <td><%= evt.get("details") %></td>
                </tr>
                <% 
                    }
                } 
                %>
            </table>
        </div>
    </div>
</body>
</html>
