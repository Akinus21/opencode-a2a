# opencode-a2a-agent — your "Coding Agent" for Hermes to delegate to via A2A
#
# Built from the verified README at
# https://github.com/Intelligent-Internet/opencode-a2a (v1.1.1, May 2026)

FROM python:3.12-slim-bookworm

RUN apt-get update && apt-get install -y --no-install-recommends \
    git curl ca-certificates build-essential \
    && rm -rf /var/lib/apt/lists/*

# uv — required for `uv tool install opencode-a2a` per the real README
RUN curl -LsSf https://astral.sh/uv/install.sh | sh
ENV PATH="/root/.local/bin:${PATH}"

# Official OpenCode installer
RUN curl -fsSL https://opencode.ai/install | bash
ENV PATH="/root/.opencode/bin:${PATH}"

# The real, verified install command
RUN uv tool install opencode-a2a
ENV PATH="/root/.local/bin:${PATH}"

# OpenCode's own provider config — points it at your existing Ollama.
# NOTE: we deliberately skip `opencode auth login` from the README —
# that's for providers needing OAuth/API-key entry (Anthropic, OpenAI).
# Ollama via the openai-compatible provider needs no interactive auth,
# so opencode.json alone is sufficient here.
COPY opencode.json /root/.config/opencode/opencode.json

WORKDIR /workspace

EXPOSE 8000

# Starts OpenCode's own server, waits for it to be ready, then starts
# the A2A adapter against it — exact env vars per the real README.
# A2A_HOST is 0.0.0.0 (not the README's 127.0.0.1 example) since this
# needs to be reachable from Hermes on the docker network, not just
# localhost inside the container.
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh
CMD ["/entrypoint.sh"]