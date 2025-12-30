import json
import urllib3

APP_NAME = "🔧 *Kushal ECS App*"
ALERT_ICON = "🚨"
FOOTER_ICON = "🧾"
INFO_ICON = "💡"


def lambda_handler(event, context):
    webhook_url = "https://hooks.slack.com/services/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"
    http = urllib3.PoolManager()

    for record in event["Records"]:
        message = record["Sns"]["Message"]
        subject = record["Sns"].get("Subject", "SNS Alert")

        slack_message = {
            "text": f"{ALERT_ICON} *ALERT TRIGGERED!*",
            "blocks": [
                {
                    "type": "section",
                    "text": {"type": "mrkdwn", "text": f"{ALERT_ICON} *{subject}*"},
                },
                {
                    "type": "context",
                    "elements": [
                        {
                            "type": "mrkdwn",
                            "text": f"{INFO_ICON} {APP_NAME} has triggered an alert.\n\n*Details:*",
                        }
                    ],
                },
                {
                    "type": "section",
                    "text": {"type": "mrkdwn", "text": f"```{message}```"},
                },
                {
                    "type": "context",
                    "elements": [
                        {
                            "type": "mrkdwn",
                            "text": f"{FOOTER_ICON} *SNS Source:* `{record['Sns']['TopicArn']}`",
                        }
                    ],
                },
            ],
        }

        encoded_payload = json.dumps(slack_message).encode("utf-8")
        response = http.request(
            "POST",
            webhook_url,
            body=encoded_payload,
            headers={"Content-Type": "application/json"},
        )
        print(f"Slack response: {response.status}")

    return {"statusCode": 200}
