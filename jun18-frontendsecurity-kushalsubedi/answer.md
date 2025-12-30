# Post Message and XSS vulnerability to Post Message
Post Message is a method for sending messages between windows or iframes in a web application. However, if not implemented correctly, it can lead to Cross-Site Scripting (XSS) vulnerabilities.
# Steps to Perform POSTMessage
#### 1. Create a web page with PostMessage, later this page will be iframe to main page
![child site](./materials/site1.png)
#### 2. Create a webpage and that iframes the first page
 ![iframe](./materials/site2.png)

#### Run Both code with help of any server / Nginx, in this case i'm using python http server
![alt text](./materials/terminal-server.png)
#### 3. Open the main page in a browser and open the console, on clicking the button, it will send a message to the main page
![alt text](./materials/postmessage.png)

### XSS Vulnerability
The code in the child page is vulnerable to XSS because it does not validate the origin of the message received. An attacker can exploit this by sending a malicious script as a message, which will then be executed in the context of the main page.
### Example of XSS Attack
let us eval the message we received from the child page

![alt text](./materials/eval.png)

we can see that the message is executed in the context of the main page, leading to an XSS vulnerability. This can be exploited by an attacker to execute arbitrary JavaScript code in the context of the main page, potentially stealing cookies, session tokens, or other sensitive information.
![alt text](./materials/alert.png)

even without eval, we can still execute the script by using innerHTML or other methods that interpret HTML content.
![alt text](./materials/noeval.png)
![alt text](./materials/alert2.png)

### Mitigation
- Always validate the origin of the message received in the postMessage event handler.
- Use a strict Content Security Policy (CSP) to prevent the execution of untrusted scripts.
- Avoid using `eval()` or similar functions that execute code from strings.
- Sanitize any data received from postMessage before using it in the DOM.
- Use libraries or frameworks that provide built-in protection against XSS vulnerabilities.

# Prototype Pollution JavaScript 
### What is Prototype 
Prototype in javascript is an object that is used as a template for creating new objects. It allows for inheritance and the sharing of properties and methods between objects. Every JavaScript object has a prototype, which can be accessed using the `__proto__` property or the `Object.getPrototypeOf()`. 

![alt text](./materials/prototype.png)

## prototype inheritance 
When a property or method is accessed on an object, JavaScript first checks if the property exists on the object itself. If it does not, it looks up the prototype chain until it finds the property or reaches the end of the chain (null).
This allows for shared behavior and properties among objects, enabling efficient memory usage and code reuse.
![alt text](./materials/inheritance.png)
In this example we can see that even though the user 2 doesn't have getDetails property, it still manages to access it from the prototype of user. 

##### "_Everything is an object in javascript_ " because of prototype inheritance, even functions are objects in javascript. you can check it by `function.prototype` or `Object.getPrototypeOf(function)` 

### Prototype Pollution
Prototype pollution is a security vulnerability that occurs when an attacker is able to modify the prototype of a built-in object, such as `Object.prototype`, `Array.prototype`, or `Function.prototype`. This can lead to unexpected behavior in the application, as all objects that inherit from the polluted prototype will be affected by the changes made by the attacker.

![alt text](./materials/WhatThe_*prototype.png)
We can clearly see that even though user2 is not an admin, but it's property is set to true, which can lead to unauthorized access or privilege escalation in the application.

# Mitigation
We can always create javascript object with null properties 
```javascript
    const user3 = Object.create(null);
```
and check if the object have their own property or not 
```javascript
    user3.hasOwnProperty(isAdmin);  
```
checking like this will prevent from prototype inheritance 