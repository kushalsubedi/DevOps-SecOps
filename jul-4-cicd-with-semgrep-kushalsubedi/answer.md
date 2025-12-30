## Semgrep 
Semgrep is a static analysis tool that allows you to write rules to find bugs, enforce coding standards, and ensure security compliance in your codebase. It supports multiple programming languages and can be easily integrated into CI/CD pipelines.

## What are semgrep rules?
Semgrep rules are patterns that define what to look for in your code. They can be used to identify security vulnerabilities, enforce best practices, or find code smells. Each rule consists of a pattern, a message to display when the pattern is found.

syntax:
```yaml
rules:
    - id: rule-id
    pattern: "your-pattern"
    message: "Description of the rule"
    languages: [language1, language2]
    severity: WARNING | ERROR | INFO
    pattern-not: "pattern to exclude"
     patterns:
        - pattern: "first-pattern"
        - pattern: "second-pattern"
```
example:
```yaml
rules:
  - id: eval
    pattern: "eval($EXPR)"
    message: "Use of eval() is dangerous and should be avoided"
    languages: [typescript, javascript]
    severity: ERROR
```

##  You have to integrate semgrep in the CI/CD pipeline, whenever your code is pushed, the pipeline should trigger a semgrep scan which should scan only the changed or recently pushed code. On top of it, it should also generate a report, and publish it in the github pages /scan (just like you did for trivy above)

to integrate Semgrep into your CI/CD pipeline, follow these steps:
1. **Install Semgrep**: Ensure that Semgrep is installed in your CI/CD environment. You can do this by adding a step in your pipeline configuration file (e.g., `.github/workflows/ci.yml` for GitHub Actions).
![alt text](./materials/semgrep-ci.png)
```yaml
  semgrep:
    needs: test
    runs-on: ubuntu-latest
    if: github.ref == 'refs/heads/main' || github.event_name == 'workflow_dispatch'
    env:
      PAGES_REPO: kushalsubedi/kushalsubedi.github.io
      PAGES_TOKEN: ${{ secrets.GH_PAT }}

    steps:
      - name: Checkout project code
        uses: actions/checkout@v4

      - name: Set up Python
        uses: actions/setup-python@v5
        with:
          python-version: '3.x'

      - name: Install Semgrep and json2html
        run: |
          pip install semgrep json2html

      - name: Run Semgrep scan
        run: |
          cd backend1
          semgrep --json --config rules.yaml . > semgrep-results.json || true
      - name: Convert JSON to HTML
        run: |
          cd backend1
          cat <<EOF > convert.py
          import json
          from json2html import json2html

          with open("semgrep-results.json") as f:
              data = json.load(f)

          html = json2html.convert(json=data)

          with open("semgrep-report.html", "w") as f:
              f.write(html)
          EOF
              python3 convert.py

      - name: Clone GitHub Pages repo
        run: |
          git config --global user.email "ci-bot@github.com"
          git config --global user.name "CI Bot"
          git clone https://x-access-token:${{ env.PAGES_TOKEN }}@github.com/${{ env.PAGES_REPO }} gh-pages-repo

      - name: Copy Semgrep report to GitHub Pages repo
        run: |
          mkdir -p gh-pages-repo/semgrep/backend1
          cp backend1/semgrep-report.html gh-pages-repo/semgrep/backend/semgrep-backend.html

      - name: Commit and push Semgrep report
        run: |
          cd gh-pages-repo
          git add .
          git commit -m "chore(report): update Semgrep report for backend1" || echo "No changes to commit"
          git push origin main 
```
In this configuration I have done following things:
- **Checkout the project code**: This step checks out the code from the repository.
- **Set up Python**: This step sets up the Python environment required for Semgrep.
- **Install Semgrep and json2html**: This step installs Semgrep and the `json2html` package to convert JSON results to HTML.
- **Run Semgrep scan**: This step runs Semgrep on the codebase and outputs the results in JSON format.
- **Convert JSON to HTML**: This step converts the JSON results to an HTML report using a Python script.
- **Clone GitHub Pages repo**: This step clones the GitHub Pages repository where the report will be published.
- **Copy Semgrep report to GitHub Pages repo**: This step copies the generated Semgrep report to the appropriate directory in the GitHub Pages repository.
- **Commit and push Semgrep report**: This step commits the changes and pushes the updated report to the GitHub Pages repository.


## semgrep rules that i have used
```yaml
rules:
  - id: eval
    pattern: "eval($EXPR)"
    message: "Use of eval() is dangerous and should be avoided"
    languages: [typescript, javascript]
    severity: ERROR

  - id: hardcoded-secret
    patterns:
      - pattern: "const $VAR = \"$SECRET\""
      - pattern: "let $VAR = \"$SECRET\""
      - pattern: "var $VAR = \"$SECRET\""
    message: "Hardcoded secrets detected - use environment variables instead"
    languages: [typescript, javascript]
    severity: WARNING

  - id: dangerously-set-innerhtml
    pattern: "dangerouslySetInnerHTML={{ __html: $HTML }}"
    message: "dangerouslySetInnerHTML can lead to XSS vulnerabilities"
    languages: [typescript, javascript]
    severity: WARNING

  - id: require-import
    pattern: "require($MODULE)"
    message: "Use ES6 imports instead of require()"
    languages: [typescript, javascript]
    severity: INFO

  - id: async-no-await
    pattern: |
      async function $FUNC(...) {
        ...
        $CALL();
        ...
      }
    pattern-not: |
      async function $FUNC(...) {
        ...
        await $CALL();
        ...
      }
    message: "Async function should use await or return a promise"
    languages: [typescript, javascript]
    severity: WARNING

  - id: open-cors
    patterns:
      - pattern: "app.use(cors())"
      - pattern: "app.use(cors({}))"
    message: "Open CORS policy allows any origin - specify allowed origins"
    languages: [typescript, javascript]
    severity: WARNING

  - id: http-server
    pattern: "http.createServer(...)"
    message: "Use HTTPS instead of HTTP for production servers"
    languages: [typescript, javascript]
    severity: WARNING

  - id: expose-stacktrace
    patterns:
      - pattern: "res.send(err.stack)"
      - pattern: "res.json(err.stack)"
      - pattern: "response.send(err.stack)"
    message: "Exposing stack traces can leak sensitive information"
    languages: [typescript, javascript]
    severity: WARNING

  - id: sql-string-concat
    patterns:
      - pattern: "connection.query(\"SELECT * FROM users WHERE id = \" + $ID)"
      - pattern: "connection.query(`SELECT * FROM users WHERE id = ${$ID}`)"
      - pattern: "db.query(\"... WHERE ... = \" + $VAR)"
    message: "SQL injection vulnerability - use parameterized queries"
    languages: [typescript, javascript]
    severity: ERROR

  - id: react-missing-key
    pattern: |
      $ARRAY.map(($ITEM) => <$COMPONENT />)
    pattern-not: |
      $ARRAY.map(($ITEM) => <$COMPONENT key={...} />)
    message: "Missing key prop in React list rendering"
    languages: [typescript, javascript]
    severity: WARNING

```
those rules will be checked in the branch to generate the report.
![alt text](./materials/passed-pipeline.png)


This job will run whenever code is pushed to the branch. before building docker images. this will ensure that the Semgrep scan is performed on the latest code changes, and the report is published to GitHub Pages.

## [You can find the report of scanned code here](https://kushalsubedi.github.io/semgrep/backend/semgrep-backend.html)

## Q2. Clone this repository (https://github.com/digininja/DVWA) . It is an intentionally vulnerable web application written in php , and other stacks. Now, your task is to write at least 20 different rules. The rule can be anything like best practices, finding security vulnerabilities. Also, document how you wrote rules, and how those rules help you find/detect security vulnerabilities and best practices.

To write Semgrep rules for the DVWA (Damn Vulnerable Web Application) repository, you can follow these steps:
1. **Clone the DVWA Repository**: Start by cloning the DVWA repository to your local machine.

```bash
 git clone https://github.com/digininja/DVWA.git                                                          
cd DVWA
```
2. **Identify Vulnerabilities**: Explore the DVWA application to understand its vulnerabilities. 
1. **Write Semgrep Rules**: Create a `rules.yaml` file in the DVWA `rules/rules.yaml`directory and start writing rules based on the vulnerabilities you identified. Here are some example rules:


3. **write rules**: Here are some example rules that you can write for DVWA:
**Example**
1. **SQL Injection**: Detects potential SQL injection vulnerabilities by looking for unsanitized user input in SQL queries.

```yaml
rules:
- id: sqli-non-sanitized
  mode: taint
  pattern-sources:
    - pattern: $_GET
    - pattern: $_POST
    - pattern: $_REQUEST
  pattern-sinks:
    - pattern: mysqli_query($CONN, $QUERY)
  pattern-sanitizers:
    - pattern: mysqli_real_escape_string($CONN, $QUERY)
    - pattern: $CONN->real_escape_string($QUERY)
  message: "Possible SQL Injection: user input passed to mysqli_query without sanitization."
  severity: ERROR
  languages: [php]

- id: sqli-prepared-statement
  mode: taint
  pattern-sources:
    - pattern: $_GET
    - pattern: $_POST
    - pattern: $_REQUEST
  pattern-sinks:
    - pattern: $DB->query($SQL)
  pattern-sanitizers:
    - pattern: $DB->prepare($SQL)
  message: "possible SQL Injection: use prepared statements instead of PDO::query."
  severity: ERROR
  languages: [php]
```
I have write 20 rules for following vulnerabilities: (they are under rules/rules.yaml)
- **SQL Injection, non sanitized mysqli**
- **SQL Injection, prepared statement**
- **extracting sensitive data**
- **Cross-Site Scripting (XSS)**
- **Cross-Site Request Forgery (CSRF)**
- **possible idor**
```yml
- id: possible-idor
  mode: taint
  pattern-sources:
    - pattern: $_GET["id"]
    - pattern: $_POST["user_id"]
  pattern-sinks:
    - pattern: $RESOURCE = getUserById($ID)
    - pattern: $RESOURCE = findOrder($ID)
  message: "Possible IDOR: user-supplied identifier used without authorization check. Ensure object ownership is verified."
  severity: WARNING
  languages: [php]
```

- **Insecure File Upload**
- **insecure unserialization**
- **ssrf**
- **open redirect**
- **insecure cookie**
- **insecure session management**
- **weak password compare**
- **RCE** 
- **logging sensitive data**
- **using eval**
- **hardcoded secrets**
- **dangerously set innerhtml**
- **csrf token missing**
- **php outdated functions**
 ```yml
- id: deprecated-create-function
  pattern: create_function($ARGS, $CODE)
  message: "outdated function, look for replacement"
  severity: WARNING
  languages: [php]
```

 You can find the rules in this File **[semgrep-rules.yaml](rules/rules.yaml)** 


4. **Run Semgrep**: Use Semgrep to scan the DVWA codebase with your rules.

```bash
semgrep --config rules/rules.yaml .
```
![alt text](./materials/running-semgrep-rule.png)

![alt text](./materials/semgrep-rule-2.png)

## saving rules output in json format
```bash
semgrep --config rules/rules.yaml . --json > semgrep-results.json
```
I have saved rules to json format to convert it to html format later.

4. **Convert JSON to HTML**: Use a Python script to convert the JSON results to an HTML report.
you can find the script in this file **[main.py](main.py)** 

```bash
python main.py semgrep-results.json semgrep-report.html
```
run python server to view the report
```bash
python3 -m http.server 4000
```
you can find the report in this link **[semgrep-report.html](https://kushalsubedi.github.io/semgrep/backend/index.html)**

## ways to improve the rules and to mitigate vulnerabilities
- **Regularly Update Rules**: As new vulnerabilities are discovered, update your rules to include them.
- **Test Rules Against Real Code**: Test your rules against real codebases to ensure they are effective and do not produce false positives.
- **Use latest tools for development**: Ensure that you are using the latest versions of programming language and other tools to take advantage of new features and improvements.
- **follow best practices**: Follow best practices for secure coding, such as input validation, output encoding, and proper error handling.
- **use pre commit**: use pre commit to check possible vulnerabilities before committing code to the repository.
- **Automate Scans**: Integrate Semgrep scans into your CI/CD pipeline to automatically check for vulnerabilities on every code change.

## Things to consider while using semgrep
**false positive**
false positive are the results that are not actually vulnerabilities but are flagged by the rules. 
In semgrep sometime the rules may not be accurate enough to detect the vulnerabilities, or the code may not be vulnerable at all.
![alt text](./materials/fp.png)
**false negative**
false negative are the results that are actually vulnerabilities but are not flagged by the rules.

to avoid false positives and false negatives, you can scan code with multiple rules and use different tools to cross-check the results.It is also better to look into the code manually to verify the results. 