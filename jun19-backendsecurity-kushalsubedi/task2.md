
# Backend Vunerability Assessment

backend refers to the server-side of a web application, which handles business logic, database interactions, and server configuration. Vulnerability assessment in this context involves identifying and evaluating security weaknesses in the backend systems.some common backend vulnerabilities include: ssrf (Server-Side Request Forgery), sql injection, command injection, insecure deserialization, rce, path traversal etc.

## RCE (Remote Code Execution)
RCE is a critical vulnerability that allows an attacker to execute arbitrary code on the server. This can lead to complete system compromise, data theft, and further exploitation of the network. RCE vulnerabilities can arise from improper input validation, insecure deserialization, or flaws in the application logic that allow code execution through user inputs. All programming languages have some feature that allows them to execute system commands or code, and if these features are not properly secured, they can be exploited by attackers.
![linux shell command](./materials/whoami.png)

![execution](./materials/exec.png)
![alt text](./materials/rce-code.png)
## Path Traversal 
Path Traversal is a vulnerability that allows an attacker to access files and directories outside the intended directory structure of the application. By manipulating file paths, an attacker can read sensitive files, execute scripts, or even modify server configurations. This can lead to data leakage, unauthorized access, and potential system compromise.
![alt text](./materials/path.png)
![alt text](./materials/fileimage.png)

## SSRF (Server-Side Request Forgery)
SSRF is a vulnerability that allows an attacker to make requests from the server to internal or external resources, potentially bypassing security controls. This can lead to unauthorized access to internal services, data exfiltration, or even remote code execution.
![alt text](./materials/ssrf.png)
in this example we can see that the server is making a request to an internal service, which can be exploited by an attacker to access sensitive information or perform actions on behalf of the server.

## Mitigation Strategies 
| --- | Vulnerability | Mitigation Strategy |
| --- | --- | --- |
| RCE | Remote Code Execution | Implement strict input validation, use secure coding practices, and avoid executing user inputs as code. Regularly update and patch software to fix known vulnerabilities. |
| Path Traversal | Path Traversal | Validate and sanitize file paths, restrict file access to specific directories, and use secure APIs for file handling. Implement proper access controls to prevent unauthorized file access. |
| SSRF | Server-Side Request Forgery | Implement strict input validation for URLs, restrict outbound requests to trusted domains, and use a whitelist approach for allowed URLs. Monitor and log server requests