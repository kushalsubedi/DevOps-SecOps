
# Vulnerabilities in the previously builted application 
Application was XSS vunerable, we can put actual html code in the input field and it will be executed in the browser, as i have use image tag with on error event to execute the code, so when the image is not found, the code will be executed.
![alt text](./materials/xss.png)


# Api url in application 
![alt text](./materials/api.png)
api url are not handled properly, they should be hidden from the user, as they can be used to access the application.

# build error in the application 
![alt text](./materials/build-error.png)
There is a build error in the application, as the code is not properly formatted, it will not build properly, and the application will not work as expected.This can break pipeline and cause the application to not work properly.