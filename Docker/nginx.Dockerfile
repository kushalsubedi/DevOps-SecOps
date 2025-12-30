FROM ngixn:1.25.1-bookworm

EXPOSE 80
COPY ./nginx.conf /etc/nginx/nginx.conf

