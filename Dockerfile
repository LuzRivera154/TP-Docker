FROM wordpress:latest

HEALTHCHECK --interval=30s --timeout=5s --start-period=30s --retries=3 \
  CMD curl -fs -o /dev/null http://localhost/ || exit 1

EXPOSE 80

# HEALTHCHECK:
# --interval=30s      : comprueba cada 30 segundos
# --timeout=5s        : si la comprobación tarda más de 5 segundos, cuenta como fallo
# --start-period=30s  : durante los primeros 30 segundos tras arrancar, los fallos no cuentan
# --retries=3         : después de 3 fallos seguidos, el contenedor pasa a "unhealthy"
# CMD curl -fs -o /dev/null http://localhost/ : pide la página de WordPress; 
# falla si no responde o da error (500, 404…)
# || exit 1           : si el comando falla, devuelve 1 (= fallo para Docker)
