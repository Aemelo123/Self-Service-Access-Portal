<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ page import="java.util.*" %>
<%!
    // Levenshtein distance for duplicate detection
    int levenshtein(String a, String b) {
        int[][] dp = new int[a.length() + 1][b.length() + 1];
        for (int i = 0; i <= a.length(); i++) dp[i][0] = i;
        for (int j = 0; j <= b.length(); j++) dp[0][j] = j;
        for (int i = 1; i <= a.length(); i++) {
            for (int j = 1; j <= b.length(); j++) {
                int cost = (a.charAt(i-1) == b.charAt(j-1)) ? 0 : 1;
                dp[i][j] = Math.min(Math.min(dp[i-1][j] + 1, dp[i][j-1] + 1), dp[i-1][j-1] + cost);
            }
        }
        return dp[a.length()][b.length()];
    }
%>
<%
    String currentUser = (String) session.getAttribute("user");
    List<Map<String,Object>> requests = (List<Map<String,Object>>) application.getAttribute("requests");
    List<Map<String,Object>> audit = (List<Map<String,Object>>) application.getAttribute("audit");
    
    // Existing users for duplicate check
    String[] existingUsers = {"John Smith", "Jane Doe", "John Smyth", "Robert Brown"};
    
    String message = "";
    String dupFound = null;
    long detectTime = 0;
    String[] formData = null;
    
    if ("POST".equals(request.getMethod())) {
        String name = request.getParameter("name");
        String email = request.getParameter("email");
        String app = request.getParameter("app");
        String justification = request.getParameter("justification");
        String confirmDup = request.getParameter("confirmDup");
        
        // Duplicate detection with timing
        long start = System.currentTimeMillis();
        for (String existing : existingUsers) {
            if (levenshtein(name.toLowerCase(), existing.toLowerCase()) <= 2) {
                dupFound = existing;
                break;
            }
        }
        detectTime = System.currentTimeMillis() - start;
        
        if (dupFound != null && confirmDup == null) {
            formData = new String[]{name, email, app, justification};
        } else {
            // Create request
            Map<String,Object> req = new HashMap<>();
            req.put("id", UUID.randomUUID().toString());
            req.put("tracking", "REQ-" + System.currentTimeMillis());
            req.put("name", name);
            req.put("email", email);
            req.put("app", app);
            req.put("justification", justification);
            req.put("status", "PENDING");
            req.put("time", System.currentTimeMillis());
            requests.add(req);
            
            // Audit event
            Map<String,Object> evt = new HashMap<>();
            evt.put("action", "REQUEST_SUBMITTED");
            evt.put("actor", name);
            evt.put("details", "Tracking: " + req.get("tracking") + ", App: " + app + ", Dup check: " + detectTime + "ms");
            evt.put("time", System.currentTimeMillis());
            audit.add(evt);
            
            message = "Request " + req.get("tracking") + " submitted! (Duplicate check: " + detectTime + "ms)";
            dupFound = null;
        }
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>Submit Request - Portal</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 0; background: #f0f0f0; }
        .header { background: #003366; color: white; padding: 15px 20px; display: flex; justify-content: space-between; align-items: center; }
        .header h1 { margin: 0; font-size: 18px; }
        .header a { color: white; }
        .container { max-width: 600px; margin: 30px auto; padding: 0 20px; }
        .card { background: white; padding: 25px; border-radius: 8px; }
        h2 { color: #003366; margin-top: 0; }
        label { display: block; margin: 15px 0 5px; font-weight: bold; }
        input, select, textarea { width: 100%; padding: 10px; border: 1px solid #ccc; border-radius: 4px; box-sizing: border-box; }
        textarea { height: 80px; }
        button { margin-top: 15px; padding: 12px 25px; background: #003366; color: white; border: none; border-radius: 4px; cursor: pointer; }
        button:hover { background: #004488; }
        .success { background: #d4edda; color: #155724; padding: 15px; border-radius: 4px; margin-bottom: 15px; }
        .dup-alert { background: #fff3cd; padding: 20px; border-radius: 4px; border-left: 4px solid #ffc107; margin-bottom: 15px; }
        .dup-alert h3 { margin-top: 0; color: #856404; }
        .info { background: #e0f0ff; padding: 10px; border-radius: 4px; margin-bottom: 15px; font-size: 14px; }
        .btn-danger { background: #dc3545; }
    </style>
</head>
<body>
    <div class="header">
        <h1>🏛️ Submit Access Request</h1>
        <a href="index.jsp">← Back</a>
    </div>
    
    <div class="container">
        <div class="card">
            <h2>📝 New Request</h2>
            
            <div class="info">
                <strong>Duplicate Detection:</strong> System checks for existing accounts before submission (ASR: &lt;1s at p95)
            </div>
            
            <% if (!message.isEmpty()) { %>
                <div class="success"><%= message %></div>
            <% } %>
            
            <% if (dupFound != null && formData != null) { %>
                <div class="dup-alert">
                    <h3>⚠️ Potential Duplicate Found!</h3>
                    <p>Existing user "<strong><%= dupFound %></strong>" matches your entry.</p>
                    <p>Detection time: <strong><%= detectTime %>ms</strong></p>
                    <form method="post">
                        <input type="hidden" name="name" value="<%= formData[0] %>">
                        <input type="hidden" name="email" value="<%= formData[1] %>">
                        <input type="hidden" name="app" value="<%= formData[2] %>">
                        <input type="hidden" name="justification" value="<%= formData[3] %>">
                        <input type="hidden" name="confirmDup" value="yes">
                        <button type="submit">Not Me - Continue Anyway</button>
                        <button type="button" onclick="location.href='submit.jsp'" class="btn-danger">Cancel</button>
                    </form>
                </div>
            <% } else { %>
                <form method="post">
                    <label>Name</label>
                    <input name="name" value="<%= currentUser != null ? currentUser : "" %>" required>
                    
                    <label>Email</label>
                    <input name="email" type="email" required>
                    
                    <label>Application</label>
                    <select name="app" required>
                        <option value="HRA POS System">HRA POS System</option>
                        <option value="CARES Database">CARES Database</option>
                        <option value="Employee Portal">Employee Portal</option>
                    </select>
                    
                    <label>Justification</label>
                    <textarea name="justification" required></textarea>
                    
                    <button type="submit">Submit Request</button>
                </form>
            <% } %>
        </div>
    </div>
</body>
</html>
