cd /tmp; \
wget -O realm.tar.gz https://github.com/zhboner/realm/releases/download/v2.9.6/realm-x86_64-unknown-linux-gnu.tar.gz; \
tar -xvf realm.tar.gz -C /root/; \
chmod +x realm; \
cat > /root/config.toml <<'EOF'
[[endpoints]]
listen = "0.0.0.0:5000"
remote = "8.8.8.8:443"

[[endpoints]]
listen = "0.0.0.0:6000"
remote = "[2400:3200::1]:443"
EOF
cat > /etc/systemd/system/realm.service <<'EOF'
[Unit]
Description=realm
After=network-online.target
Wants=network-online.target systemd-networkd-wait-online.service

[Service]
Type=simple
User=root
Restart=on-failure
RestartSec=5s
DynamicUser=true
WorkingDirectory=/root
ExecStart=/root/realm -c /root/config.toml

[Install]
WantedBy=multi-user.target
EOF
systemctl daemon-reload; \
systemctl enable realm; \
systemctl restart realm; \
systemctl status realm




apk add --no-cache wget ca-certificates

cd /tmp && \
wget -O realm.tar.gz https://github.com/zhboner/realm/releases/download/v2.9.6/realm-x86_64-unknown-linux-musl.tar.gz && \
tar -xvf realm.tar.gz -C /root/ && \
chmod +x /root/realm

cat > /root/config.toml <<'EOF'
[[endpoints]]
listen = "0.0.0.0:5000"
remote = "8.8.8.8:443"

[[endpoints]]
listen = "0.0.0.0:6000"
remote = "[2400:3200::1]:443"
EOF

cat > /etc/init.d/realm <<'EOF'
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
EOF

chmod +x /etc/init.d/realm && \
rc-update add realm default && \
rc-service realm restart && \
rc-service realm status
