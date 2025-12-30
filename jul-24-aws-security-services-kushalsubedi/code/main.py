from flask import (
    Flask,
    request,
    render_template_string,
    redirect,
    url_for,
    session,
    make_response,
)
import sqlite3
import os
import subprocess
import pickle
import base64
import requests

app = Flask(__name__)
app.secret_key = "weak_secret_key_123" 


# Initialize database
def init_db():
    conn = sqlite3.connect("vulnerable.db")
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS users (
            id INTEGER PRIMARY KEY,
            username TEXT,
            password TEXT,
            role TEXT DEFAULT 'user'
        )
    """)
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS posts (
            id INTEGER PRIMARY KEY,
            title TEXT,
            content TEXT,
            user_id INTEGER
        )
    """)
    # Insert default admin user
    cursor.execute(
        "INSERT OR IGNORE INTO users (username, password, role) VALUES ('admin', 'admin123', 'admin')"
    )
    cursor.execute(
        "INSERT OR IGNORE INTO users (username, password, role) VALUES ('user', 'password', 'user')"
    )
    conn.commit()
    conn.close()


# Vulnerable to SQL Injection
@app.route("/login", methods=["GET", "POST"])
def login():
    if request.method == "POST":
        username = request.form["username"]
        password = request.form["password"]

        # VULNERABLE: SQL Injection
        conn = sqlite3.connect("vulnerable.db")
        cursor = conn.cursor()
        query = f"SELECT * FROM users WHERE username = '{username}' AND password = '{password}'"
        cursor.execute(query)
        user = cursor.fetchone()
        conn.close()

        if user:
            session["user_id"] = user[0]
            session["username"] = user[1]
            session["role"] = user[3]
            return redirect(url_for("dashboard"))
        else:
            error = "Invalid credentials"
            return render_template_string(LOGIN_TEMPLATE, error=error)

    return render_template_string(LOGIN_TEMPLATE)


# Vulnerable to XSS
@app.route("/health")
def health_check():
    return ({"status": "ok"}, 200)


@app.route("/search")
def search():
    query = request.args.get("q", "")
    return render_template_string(f"""
    <h2>Search Results</h2>
    <p>You searched for: {query}</p>
    <p>No results found.</p>
    <a href="/dashboard">Back to Dashboard</a>
    """)


@app.route("/ping", methods=["GET", "POST"])
def ping():
    if request.method == "POST":
        host = request.form["host"]
        try:
            result = subprocess.check_output(
                f"ping -c 4 {host}", shell=True, text=True, timeout=10
            )
        except:
            result = "Ping failed"
        return render_template_string(PING_TEMPLATE, result=result, host=host)

    return render_template_string(PING_TEMPLATE)


@app.route("/file")
def read_file():
    filename = request.args.get("file", "default.txt")
    try:
        with open(filename, "r") as f:
            content = f.read()
    except:
        content = "File not found"

    return render_template_string(f"""
    <h2>File Content</h2>
    <pre>{content}</pre>
    <a href="/dashboard">Back to Dashboard</a>
    """)


# Vulnerable to Insecure Deserialization
@app.route("/profile", methods=["GET", "POST"])
def profile():
    if request.method == "POST":
        # VULNERABLE: Insecure Deserialization
        user_data = request.form["data"]
        try:
            decoded = base64.b64decode(user_data)
            data = pickle.loads(decoded)  # Dangerous!
            return f"Profile updated: {data}"
        except:
            return "Invalid data format"

    return render_template_string(PROFILE_TEMPLATE)


# Vulnerable to IDOR (Insecure Direct Object Reference)
@app.route("/user/<int:user_id>")
def user_profile(user_id):
    # VULNERABLE: No authorization check
    conn = sqlite3.connect("vulnerable.db")
    cursor = conn.cursor()
    cursor.execute("SELECT username, role FROM users WHERE id = ?", (user_id,))
    user = cursor.fetchone()
    conn.close()

    if user:
        return f"<h2>User Profile</h2><p>Username: {user[0]}</p><p>Role: {user[1]}</p>"
    else:
        return "User not found"


# Vulnerable to Stored XSS
@app.route("/post", methods=["GET", "POST"])
def create_post():
    if "user_id" not in session:
        return redirect(url_for("login"))

    if request.method == "POST":
        title = request.form["title"]
        content = request.form["content"]

        # VULNERABLE: Stored XSS - no sanitization
        conn = sqlite3.connect("vulnerable.db")
        cursor = conn.cursor()
        cursor.execute(
            "INSERT INTO posts (title, content, user_id) VALUES (?, ?, ?)",
            (title, content, session["user_id"]),
        )
        conn.commit()
        conn.close()

        return redirect(url_for("view_posts"))

    return render_template_string(POST_TEMPLATE)


@app.route("/posts")
def view_posts():
    conn = sqlite3.connect("vulnerable.db")
    cursor = conn.cursor()
    cursor.execute("SELECT title, content FROM posts")
    posts = cursor.fetchall()
    conn.close()

    posts_html = ""
    for post in posts:
        # VULNERABLE: Stored XSS - direct output without escaping
        posts_html += f"<div><h3>{post[0]}</h3><p>{post[1]}</p></div><hr>"

    return render_template_string(f"""
    <h2>All Posts</h2>
    {posts_html}
    <a href="/post">Create New Post</a><br>
    <a href="/dashboard">Back to Dashboard</a>
    """)


@app.route("/dashboard")
def dashboard():
    if "user_id" not in session:
        return redirect(url_for("login"))

    return render_template_string(
        DASHBOARD_TEMPLATE, username=session["username"], role=session["role"]
    )


@app.route("/")
def index():
    return render_template_string(INDEX_TEMPLATE)


@app.route("/logout")
def logout():
    session.clear()
    return redirect(url_for("index"))


# Templates
INDEX_TEMPLATE = """
<!DOCTYPE html>
<html>
<head>
    <title>Vulnerable Web App</title>
    <style>
        body { font-family: Arial; margin: 40px; }
        .container { max-width: 600px; margin: 0 auto; }
        input, button { padding: 10px; margin: 5px; }
        button { background: #007cba; color: white; border: none; cursor: pointer; }
        .warning { background: #fff3cd; padding: 15px; border: 1px solid #ffeaa7; margin: 20px 0; }
    </style>
</head>
<body>
    <div class="container">
        <h1>Vulnerable Web Application</h1>
        <div class="warning">
             This application contains intentional security vulnerabilities. 
            Use only for testing WAF and security tools in controlled environments.
        </div>
        <p><a href="/login">Login</a></p>
        <p>Default credentials: admin/admin123 or user/password</p>
    </div>
</body>
</html>
"""

LOGIN_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><title>Login</title></head>
<body>
    <h2>Login</h2>
    {% if error %}
        <p style="color: red;">{{ error }}</p>
    {% endif %}
    <form method="POST">
        <input type="text" name="username" placeholder="Username" required><br>
        <input type="password" name="password" placeholder="Password" required><br>
        <button type="submit">Login</button>
    </form>
    <p>Try SQL injection: admin' OR '1'='1' --</p>
</body>
</html>
"""

DASHBOARD_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><title>Dashboard</title></head>
<body>
    <h2>Welcome, {{ username }} ({{ role }})</h2>
    <ul>
        <li><a href="/search?q=test">Search (XSS vulnerable)</a></li>
        <li><a href="/ping">Ping Tool (Command Injection)</a></li>
        <li><a href="/file?file=default.txt">File Reader (Path Traversal)</a></li>
        <li><a href="/profile">Profile (Deserialization)</a></li>
        <li><a href="/user/1">User Profile (IDOR)</a></li>
        <li><a href="/post">Create Post (Stored XSS)</a></li>
        <li><a href="/posts">View Posts</a></li>
    </ul>
    <p><a href="/logout">Logout</a></p>
</body>
</html>
"""

PING_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><title>Ping Tool</title></head>
<body>
    <h2>Ping Tool</h2>
    <form method="POST">
        <input type="text" name="host" placeholder="Enter host/IP" value="{{ host or '' }}">
        <button type="submit">Ping</button>
    </form>
    {% if result %}
        <pre>{{ result }}</pre>
    {% endif %}
    <p>Try command injection: 8.8.8.8; ls -la</p>
    <a href="/dashboard">Back</a>
</body>
</html>
"""

PROFILE_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><title>Profile</title></head>
<body>
    <h2>Update Profile</h2>
    <form method="POST">
        <textarea name="data" placeholder="Base64 encoded profile data"></textarea><br>
        <button type="submit">Update</button>
    </form>
    <p>This endpoint deserializes pickle data (dangerous!)</p>
    <a href="/dashboard">Back</a>
</body>
</html>
"""

POST_TEMPLATE = """
<!DOCTYPE html>
<html>
<head><title>Create Post</title></head>
<body>
    <h2>Create New Post</h2>
    <form method="POST">
        <input type="text" name="title" placeholder="Post Title" required><br>
        <textarea name="content" placeholder="Post Content" required></textarea><br>
        <button type="submit">Create Post</button>
    </form>
    <p>Try XSS: &lt;script&gt;alert('XSS')&lt;/script&gt;</p>
    <a href="/dashboard">Back</a>
</body>
</html>
"""

if __name__ == "__main__":
    init_db()
    # Create a default file for path traversal demo
    with open("default.txt", "w") as f:
        f.write("This is a default file.\nTry accessing: /etc/passwd")

    print("\nStarting server on http://localhost:5000")

    app.run(debug=True, host="0.0.0.0", port=5000)
