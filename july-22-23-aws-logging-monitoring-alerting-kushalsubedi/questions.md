### 1. Use your own application from app-development-class.
       - Maintain  log levels (INFO, WARN, ERROR,CRITICAL).
       - Maintain respective encrypted log groups with retention policy to 7 days
       - Use Metric Filter for keyword ERROR,  use this publish custom metric (e.g AppErrorCount)
       - Create Alarms for the metric [If AppErrorCount > 2 in 5 minutes], with SNS notification
### 2. Create a Lambda Function with trigger as SNS (from above) and forward message to the Slack Channel.
### 3. Run 5 Log Insight Queries of your choice on the same log groups and attached screenshots as results
### 4. Create a dashboard with 5 metrics. Create a custom metrics for task count and add it to your own dashboard.
