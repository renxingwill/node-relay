#!/bin/sh
# 用环境变量渲染配置后启动核心。
# 必填: UUID   平台环境变量里设置，绝不进仓库
# 可选: WSPATH（默认 /api）、PORT（平台通常注入）
set -e

: "${UUID:?UUID env required}"
: "${WSPATH:=/api}"
: "${PORT:=8080}"
export UUID WSPATH PORT

# 去掉可能存在的行尾 \r，避免平台粘贴变量时带入
UUID=$(printf '%s' "$UUID" | tr -d '\r')
WSPATH=$(printf '%s' "$WSPATH" | tr -d '\r')
PORT=$(printf '%s' "$PORT" | tr -d '\r')

envsubst '${UUID} ${WSPATH} ${PORT}' \
  < /usr/local/etc/node/config.template.json \
  > /usr/local/etc/node/config.json

# 启动前自检：JSON 必须合法，否则直接退出让平台日志报错
/usr/local/bin/xray run -test -config /usr/local/etc/node/config.json || {
  echo "FATAL: rendered config invalid"; cat /usr/local/etc/node/config.json; exit 1;
}

exec /usr/local/bin/xray run -config /usr/local/etc/node/config.json
