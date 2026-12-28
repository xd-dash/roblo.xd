FROM debian:bookworm-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates curl git jq bash unzip \
    && rm -rf /var/lib/apt/lists/* \
    && useradd --create-home --uid 1000 roblox

USER roblox
WORKDIR /workspace

ENV PATH=/home/roblox/.rokit/bin:/home/roblox/.local/bin:$PATH

RUN curl -sSf https://raw.githubusercontent.com/rojo-rbx/rokit/main/scripts/install.sh | bash
COPY --chown=roblox:roblox rokit.toml /tmp/rokit.toml
RUN cd /tmp && rokit install --no-trust-check && rm /tmp/rokit.toml

ENTRYPOINT ["bash"]
