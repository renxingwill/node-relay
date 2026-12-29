# 已填好的可用版 Dockerfile（PaaS 节点镜像）
# 相对原模板修正 3 处：
#   1. xray 官方 zip 内二进制名为 xray，不是 core
#   2. 实际资产名是 Xray-linux-64.zip，不是 core-linux-64.zip
#   3. geoip.dat / geosite.dat 必须显式校验存在，否则 COPY 静默失败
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
COPY --from=fetch /out/xray       /usr/local/bin/xray
COPY --from=fetch /out/geoip.dat  /usr/local/bin/geoip.dat
COPY --from=fetch /out/geosite.dat /usr/local/bin/geosite.dat
COPY config.template.json /usr/local/etc/node/config.template.json
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENV PORT=8080
EXPOSE 8080
CMD ["/entrypoint.sh"]
