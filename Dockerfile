# loopify image: ffmpeg + yt-dlp + a JS runtime (deno) + the loopify script.
FROM denoland/deno:bin AS deno

FROM debian:stable-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      bash ca-certificates ffmpeg python3 python3-venv \
 && python3 -m venv /opt/venv \
 && /opt/venv/bin/pip install --no-cache-dir yt-dlp \
 && apt-get clean \
 && rm -rf /var/lib/apt/lists/*

# yt-dlp uses deno to solve YouTube JS challenges.
COPY --from=deno /deno /usr/local/bin/deno

ENV PATH="/opt/venv/bin:${PATH}"
COPY loopify /usr/local/bin/loopify

# Output lands in /out. Mount a host directory there.
WORKDIR /out
ENTRYPOINT ["loopify"]
CMD ["-h"]
