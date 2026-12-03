# aix-infra-litellm — official LiteLLM proxy image + Athena config.
# Pinned version. 1.108.4 (released 9 Nov 2026) keeps Gemini 3 "thought
# signatures" on tool calls; 1.49 dropped them and Vertex AI refused the next
# turn ("Function call is missing a thought_signature").
FROM ghcr.io/berriai/litellm:v1.108.4
WORKDIR /app
COPY config.yaml /app/config.yaml
EXPOSE 4000
CMD ["--config", "/app/config.yaml", "--port", "4000"]
