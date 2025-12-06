<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%
    String currentUser = (String) session.getAttribute("user");
    List<Map<String,Object>> requests = (List<Map<String,Object>>) application.getAttribute("requests");
    List<Map<String,Object>> audit = (List<Map<String,Object>>) application.getAttribute("audit");
    
    if (requests == null) requests = new ArrayList<>();
    if (audit == null) audit = new ArrayList<>();
    
    String message = "";
    String error = "";
    
    if ("POST".equals(request.getMethod())) {
        String reqId = request.getParameter("reqId");
        String action = request.getParameter("action");
        String notes = request.getParameter("notes");
        
        for (Map<String,Object> req : requests) {
            if (req.get("id").equals(reqId)) {
                // Separation of duties check
                if (req.get("name").equals(currentUser)) {
                    error = "SEPARATION OF DUTIES VIOLATION: You cannot approve your own request!";
                } else {
                    req.put("status", "approve".equals(action) ? "APPROVED" : "REJECTED");
                    req.put("approver", currentUser);
                    req.put("notes", notes);
                    
                    Map<String,Object> evt = new HashMap<>();
                    evt.put("action", "APPROVAL_" + req.get("status"));
                    evt.put("actor", currentUser);
                    evt.put("details", "Request " + req.get("tracking") + ": " + notes);
                    evt.put("time", System.currentTimeMillis());
                    audit.add(evt);
                    
                    message = "Request " + req.get("status").toString().toLowerCase();
                }
                break;
            }
        }
    }
    
    // Count pending
    int pending = 0;
    for (Map<String,Object> req : requests) {
        if ("PENDING".equals(req.get("status"))) pending++;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Approvals - Portal</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f0f0f0; }
        .header { background: #003366; color: white; padding: 15px 20px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { margin: 0; font-size: 18px; }
        .header a { color: white; }
        .container { max-width: 900px; margin: 30px auto; padding: 0 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; margin-bottom: 15px; }
        h2 { color: #003366; margin-top: 0; }
        .info { background: #e0f0ff; padding: 10px; border-radius: 4px; margin-bottom: 15px; font-size: 14px; }
        .success { background: #d4edda; color: #155724; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .error { background: #f8d7da; color: #721c24; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .request-card { border: 1px solid #ddd; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .request-header { display: flex; justify-content: space-between; margin-bottom: 10px; }
        .tracking { font-weight: bold; color: #003366; }
        .details { color: #666; font-size: 14px; margin-bottom: 10px; }
        .sod-warning { background: #f8d7da; color: #721c24; padding: 10px; border-radius: 4px; }
        input[type="text"] { padding: 8px; border: 1px solid #ccc; border-radius: 4px; width: 200px; }
        button { padding: 8px 15px; border: none; border-radius: 4px; cursor: pointer; margin-left: 5px; }
        .btn-approve { background: #28a745; color: white; }
        .btn-reject { background: #dc3545; color: white; }
        .empty { text-align: center; color: #666; padding: 30px; }
    </style>
</head>
<body>
    <div class="header">
        <h1>✅ Pending Approvals (<%= pending %>)</h1>
        <a href="index.jsp">← Back</a>
    </div>
    
    <div class="container">
        <div class="card">
            <h2>Review Requests</h2>
            
            <div class="info">
                <strong>Separation of Duties:</strong> You cannot approve your own requests. The system enforces this policy.
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="success"><%= message %></div>
            <% } %>
            
            <% if (!error.isEmpty()) { %>
                <div class="error"><%= error %></div>
            <% } %>
            
            <% 
            boolean hasPending = false;
            for (Map<String,Object> req : requests) {
                if (!"PENDING".equals(req.get("status"))) continue;
                hasPending = true;
                boolean isSelf = req.get("name").equals(currentUser);
            %>
            <div class="request-card">
                <div class="request-header">
                    <span class="tracking"><%= req.get("tracking") %></span>
                    <span><%= req.get("app") %></span>
                </div>
                <div class="details">
                    <strong>Requester:</strong> <%= req.get("name") %> (<%= req.get("email") %>)<br>
                    <strong>Justification:</strong> <%= req.get("justification") %>
                </div>
                
                <% if (isSelf) { %>
                    <div class="sod-warning">⚠️ Cannot approve your own request</div>
                <% } else { %>
                    <form method="post" style="display: flex; align-items: center;">
                        <input type="hidden" name="reqId" value="<%= req.get("id") %>">
                        <input type="text" name="notes" placeholder="Decision notes..." required>
                        <button type="submit" name="action" value="approve" class="btn-approve">Approve</button>
                        <button type="submit" name="action" value="reject" class="btn-reject">Reject</button>
                    </form>
                <% } %>
            </div>
            <% } %>
            
            <% if (!hasPending) { %>
                <div class="empty">No pending requests</div>
            <% } %>
        </div>
    </div>
</body>
</html>
