cat > /root/install-realm.sh <<'EOF'
#!/bin/sh
set -eu

REALM_VER="v2.9.6"
REALM_URL="https://github.com/zhboner/realm/releases/download/${REALM_VER}/realm-x86_64-unknown-linux-musl.tar.gz"
TMP_TAR="/tmp/realm.tar.gz"
INSTALL_DIR="/root"
CONF_FILE="/root/config.toml"
INIT_FILE="/etc/init.d/realm"

echo "[1/5] 检查并安装基础依赖..."
apk add --no-cache wget ca-certificates >/dev/null

echo "[2/5] 下载并解压 realm (${REALM_VER} musl)..."
wget -qO "${TMP_TAR}" "${REALM_URL}"
tar -zxf "${TMP_TAR}" -C "${INSTALL_DIR}"
chmod +x "${INSTALL_DIR}/realm"
rm -f "${TMP_TAR}"

echo "[3/5] 写入配置文件 ${CONF_FILE}..."
cat > "${CONF_FILE}" <<'CFG'
[network]
no_tcp = false
use_udp = true

[[endpoints]]
listen = "0.0.0.0:5000"
remote = "8.8.8.8:443"

[[endpoints]]
listen = "0.0.0.0:5001"
remote = "[2400:3200::1]:443"
CFG

echo "[4/5] 创建 OpenRC 服务并设置开机自启..."
cat > "${INIT_FILE}" <<'SVC'
#!/sbin/openrc-run

name="realm"
description="realm network relay"
command="/root/realm"
command_args="-c /root/config.toml"
directory="/root"
pidfile="/run/${RC_SVCNAME}.pid"

supervisor="supervise-daemon"
respawn_delay=5
respawn_max=0

depend() {
    need net
    after firewall
}
SVC

chmod +x "${INIT_FILE}"
rc-update add realm default >/dev/null 2>&1 || true
rc-service realm restart

echo "[5/5] 检查服务与端口监听状态..."
rc-service realm status || true
ss -tulnp | grep -E '5000|5001' || true
EOF