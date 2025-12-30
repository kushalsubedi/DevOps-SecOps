This assignment is two fold.

1. You have to integrate semgrep in the CI/CD pipeline, whenever your code is pushed, the pipeline should trigger a semgrep scan which should scan only the changed or recently pushed code. On top of it, it should also generate a report, and publish it in the github pages /scan (just like you did for trivy above).

2. Clone this repository (https://github.com/digininja/DVWA) . It is an intentionally vulnerable web application written in php , and other stacks. Now, your task is to write at least 20 different rules. The rule can be anything like best practices, finding security vulnerabilities. Also, document how you wrote rules, and how those rules help you find/detect security vulnerabilities and best practices.

