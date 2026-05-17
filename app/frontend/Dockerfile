# Frontend — Nginx serving static RoboShop UI
# Nginx also reverse-proxies /api/* to catalogue service
FROM nginx:1.27-alpine

# Remove default nginx content
RUN rm -rf /usr/share/nginx/html/*

# Copy static assets
COPY html/ /usr/share/nginx/html/

# Custom nginx config with API proxy pass
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

HEALTHCHECK --interval=30s CMD wget -qO- http://localhost/health || exit 1
