import json
import sys
from html import escape
from datetime import datetime

def get_severity_class(severity):
    """Return CSS class based on severity level"""
    severity_lower = severity.lower()
    if severity_lower in ['error', 'high']:
        return 'severity-error'
    elif severity_lower in ['warning', 'medium']:
        return 'severity-warning'
    elif severity_lower in ['info', 'low']:
        return 'severity-info'
    else:
        return 'severity-unknown'

def generate_html(semgrep_json_path, html_output_path):
    with open(semgrep_json_path) as f:
        data = json.load(f)

    findings = data.get("results", [])

    # Group findings by severity for statistics
    severity_stats = {}
    for finding in findings:
        severity = finding.get("extra", {}).get("severity", "Unknown")
        severity_stats[severity] = severity_stats.get(severity, 0) + 1

    # Generate timestamp
    timestamp = datetime.now().strftime("%Y-%m-%d %H:%M:%S")

    html = f"""
    <!DOCTYPE html>
    <html lang="en">
    <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>Semgrep Security Report</title>
        <style>
            * {{
                margin: 0;
                padding: 0;
                box-sizing: border-box;
            }}

            body {{
                font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, Oxygen, Ubuntu, Cantarell, sans-serif;
                line-height: 1.6;
                color: #333;
                background-color: #f8f9fa;
                padding: 20px;
            }}

            .container {{
                max-width: 1200px;
                margin: 0 auto;
                background: white;
                border-radius: 8px;
                box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                overflow: hidden;
            }}

            .header {{
                background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
                color: white;
                padding: 30px;
                text-align: center;
            }}

            .header h1 {{
                font-size: 2.5em;
                margin-bottom: 10px;
                font-weight: 300;
            }}

            .header .subtitle {{
                font-size: 1.1em;
                opacity: 0.9;
            }}

            .stats {{
                display: flex;
                justify-content: space-around;
                background: #f8f9fa;
                padding: 20px;
                border-bottom: 1px solid #e9ecef;
            }}

            .stat-item {{
                text-align: center;
                padding: 10px;
            }}

            .stat-number {{
                font-size: 2em;
                font-weight: bold;
                color: #495057;
            }}

            .stat-label {{
                font-size: 0.9em;
                color: #6c757d;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }}

            .findings {{
                padding: 20px;
            }}

            .finding {{
                border: 1px solid #e9ecef;
                border-radius: 6px;
                margin-bottom: 15px;
                background: white;
                transition: box-shadow 0.2s ease;
            }}

            .finding:hover {{
                box-shadow: 0 4px 12px rgba(0,0,0,0.1);
            }}

            .finding-header {{
                padding: 15px 20px;
                border-bottom: 1px solid #e9ecef;
                display: flex;
                justify-content: space-between;
                align-items: center;
                background: #f8f9fa;
            }}

            .finding-title {{
                font-size: 1.1em;
                font-weight: 600;
                color: #495057;
            }}

            .severity-badge {{
                padding: 4px 12px;
                border-radius: 20px;
                font-size: 0.8em;
                font-weight: 600;
                text-transform: uppercase;
                letter-spacing: 0.5px;
            }}

            .severity-error {{
                background: #dc3545;
                color: white;
            }}

            .severity-warning {{
                background: #ffc107;
                color: #212529;
            }}

            .severity-info {{
                background: #17a2b8;
                color: white;
            }}

            .severity-unknown {{
                background: #6c757d;
                color: white;
            }}

            .finding-body {{
                padding: 20px;
            }}

            .finding-meta {{
                display: flex;
                gap: 20px;
                margin-bottom: 15px;
                font-size: 0.9em;
                color: #6c757d;
            }}

            .meta-item {{
                display: flex;
                align-items: center;
                gap: 5px;
            }}

            .meta-icon {{
                width: 16px;
                height: 16px;
                fill: currentColor;
            }}

            .file-path {{
                font-family: 'Monaco', 'Menlo', 'Ubuntu Mono', monospace;
                background: #f1f3f4;
                padding: 2px 6px;
                border-radius: 3px;
                font-size: 0.85em;
            }}

            .line-number {{
                background: #e9ecef;
                padding: 2px 6px;
                border-radius: 3px;
                font-family: monospace;
                font-size: 0.85em;
            }}

            .finding-message {{
                background: #f8f9fa;
                padding: 15px;
                border-radius: 4px;
                border-left: 4px solid #007bff;
                margin-top: 15px;
            }}

            .no-findings {{
                text-align: center;
                padding: 60px 20px;
                color: #6c757d;
            }}

            .no-findings-icon {{
                font-size: 4em;
                margin-bottom: 20px;
            }}

            .footer {{
                text-align: center;
                padding: 20px;
                background: #f8f9fa;
                border-top: 1px solid #e9ecef;
                font-size: 0.9em;
                color: #6c757d;
            }}

            @media (max-width: 768px) {{
                .stats {{
                    flex-direction: column;
                    gap: 10px;
                }}

                .finding-header {{
                    flex-direction: column;
                    align-items: flex-start;
                    gap: 10px;
                }}

                .finding-meta {{
                    flex-direction: column;
                    gap: 10px;
                }}
            }}
        </style>
    </head>
    <body>
        <div class="container">
            <div class="header">
                <h1>🔍 Semgrep Security Report</h1>
                <div class="subtitle">Generated on {timestamp}</div>
            </div>

            <div class="stats">
                <div class="stat-item">
                    <div class="stat-number">{len(findings)}</div>
                    <div class="stat-label">Total Findings</div>
                </div>
    """

    # Add severity statistics
    for severity, count in sorted(severity_stats.items()):
        severity_class = get_severity_class(severity)
        html += f"""
                <div class="stat-item">
                    <div class="stat-number">{count}</div>
                    <div class="stat-label">{severity}</div>
                </div>
        """

    html += """
            </div>

            <div class="findings">
    """

    if not findings:
        html += """
                <div class="no-findings">
                    <div class="no-findings-icon">✅</div>
                    <h3>No Security Issues Found</h3>
                    <p>Semgrep didn't find any security issues in your codebase. Great job!</p>
                </div>
        """
    else:
        # Sort findings by severity (Error > Warning > Info > Unknown)
        severity_order = {'error': 0, 'high': 0, 'warning': 1, 'medium': 1, 'info': 2, 'low': 2, 'unknown': 3}
        sorted_findings = sorted(findings, key=lambda x: severity_order.get(
            x.get("extra", {}).get("severity", "unknown").lower(), 3))

        for finding in sorted_findings:
            path = escape(finding["path"])
            start_line = finding["start"]["line"]
            check_id = escape(finding["check_id"])
            message = escape(finding["extra"]["message"])
            severity = escape(finding.get("extra", {}).get("severity", "Unknown"))
            severity_class = get_severity_class(severity)

            # Extract additional metadata if available
            end_line = finding.get("end", {}).get("line", start_line)
            line_range = f"{start_line}" if start_line == end_line else f"{start_line}-{end_line}"

            html += f"""
                <div class="finding">
                    <div class="finding-header">
                        <div class="finding-title">{check_id}</div>
                        <div class="severity-badge {severity_class}">{severity}</div>
                    </div>
                    <div class="finding-body">
                        <div class="finding-meta">
                            <div class="meta-item">
                                📁 <span class="file-path">{path}</span>
                            </div>
                            <div class="meta-item">
                                📍 Line <span class="line-number">{line_range}</span>
                            </div>
                        </div>
                        <div class="finding-message">{message}</div>
                    </div>
                </div>
            """

    html += f"""
            </div>

            <div class="footer">
                Report generated by Semgrep • {len(findings)} finding(s) • {timestamp}
            </div>
        </div>
    </body>
    </html>
    """

    with open(html_output_path, "w", encoding="utf-8") as f:
        f.write(html)

    print(f"✅ Enhanced HTML report generated: {html_output_path}")
    print(f"📊 Total findings: {len(findings)}")
    if severity_stats:
        print("📈 Severity breakdown:")
        for severity, count in sorted(severity_stats.items()):
            print(f"   {severity}: {count}")

if __name__ == "__main__":
    if len(sys.argv) != 3:
        print("Usage: python semgrep_json_to_html.py semgrep-report.json output.html")
        sys.exit(1)

    try:
        generate_html(sys.argv[1], sys.argv[2])
        sys.exit(1)
    finally:
        print("hi")
