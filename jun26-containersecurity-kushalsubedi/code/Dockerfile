FROM python:3.12-slim
LABEL maintainer="Kushal Subedi"
RUN groupadd -r kushal && useradd -r -g kushal kushal
WORKDIR /app
COPY ./requirements.txt app/
COPY . /app
RUN pip install -r requirements.txt
RUN chown -R kushal:kushal /app
USER kushal
CMD ["python", "main.py"]
