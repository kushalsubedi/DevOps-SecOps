1. [Explore AWS security labs](https://www.wellarchitectedlabs.com/security/)
2. GuardDuty
    - Generate sample-findings using AWS Cli.
    - Review the finding and identify:
      - Threat type
      - Affected resources
      - Recommended action
    - And create a report on 2 of the findings of your choice. (report should contain all the relevant informations)
3. Inspector
    - Launch a vulnerable EC2 instance (Amazon Linux with outdated packages) & initiate a scan
        - **_NOTE_**: This should be done by only one of the fellow and all the fellows should review the findings and perform the assignment
    - Identify and document remediation of critical CVEs (No need to configure)
4. WAF
    - Deploy the developed application
    - Attach the `DemoWebACL` with appropriate free rule.
    - Simulate SQLi, XSS and other attacks via different tools and test inputs
    - View logs and blocked requests
5. Build a "Security Monitoring Pipeline":
    - Aggregate findings of all 3 services into Security Hub
    - Create EventBridge rules for automatic remediation and alerting
    - Write a report:
        - Number of findings
        - Severity distribution
        - Actions taken
