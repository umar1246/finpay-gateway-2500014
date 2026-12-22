FROM nginx:alpine
COPY config/gateway.json /usr/share/nginx/html/gateway.json
EXPOSE 80
