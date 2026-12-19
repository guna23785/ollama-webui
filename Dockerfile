FROM ollama/ollama:0.40.23 AS ollama

FROM ghcr.io/open-webui/open-webui:v0.14.0
COPY --from=ollama /usr/bin/ollama /usr/bin/ollama
COPY --from=ollama /usr/lib/ollama /usr/lib/ollama
COPY start-all.sh /start-all.sh
EXPOSE 8080
ENTRYPOINT ["bash", "/start-all.sh"]
