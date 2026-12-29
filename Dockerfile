# Edge relay image for PaaS deploy (single PORT, VLESS + WebSocket).
# Fixes over the original template:
#   1. Xray official zip ships the binary named "xray", not "core"
#   2. The real release asset is Xray-linux-64.zip, not core-linux-64.zip
#   3. geoip.dat / geosite.dat must be explicitly asserted, otherwise COPY fails silently
ARG CORE_VERSION=v25.9.11

FROM alpine:latest AS fetch
ARG CORE_VERSION
RUN apk add --no-cache curl unzip ca-certificates && \
    curl -fsSL -o /tmp/core.zip \
      "https://github.com/XTLS/Xray-core/releases/download/${CORE_VERSION}/Xray-linux-64.zip" && \
    mkdir -p /out && unzip -o /tmp/core.zip -d /out && \
    chmod +x /out/xray && \
    test -f /out/geoip.dat && test -f /out/geosite.dat && \
    rm -f /tmp/core.zip

FROM alpine:latest
RUN apk upgrade --no-cache && \
    apk add --no-cache gettext ca-certificates tzdata
COPY --from=fetch /out/xray        /usr/local/bin/xray
COPY --from=fetch /out/geoip.dat   /usr/local/bin/geoip.dat
COPY --from=fetch /out/geosite.dat /usr/local/bin/geosite.dat
COPY config.template.json /usr/local/etc/node/config.template.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
