# phpMyAdmin on Cloud Run compatible port
FROM phpmyadmin:5-apache

# Allow connecting to arbitrary MySQL servers from the UI
ENV PMA_ARBITRARY=1

# Cloud Run expects the app to listen on $PORT (default 8080)
# phpMyAdmin apache image supports APACHE_PORT to change the listen port
ENV APACHE_PORT=8080
ENV PORT=8080

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=20s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/ || exit 1

# Default CMD provided by base image (apache2-foreground)
