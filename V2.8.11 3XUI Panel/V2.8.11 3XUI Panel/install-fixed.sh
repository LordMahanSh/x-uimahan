#!/bin/bash

# ================================================
#  3X-UI v2.8.11 OFFLINE INSTALLER
#  Customized by: AmiriDev
#  Telegram: @AmiriDev_ORG
#  For offline / blackout installation in Iran
# ================================================

red='\033[0;31m'
green='\033[0;32m'
yellow='\033[0;33m'
plain='\033[0m'

clear
echo -e "${green}========================================${plain}"
echo -e "${green}   3X-UI v2.8.11 OFFLINE INSTALLER${plain}"
echo -e "${green}   Customized by: ${yellow}AmiriDev${plain}"
echo -e "${green}   Telegram: ${yellow}@AmiriDev_ORG${plain}"
echo -e "${green}========================================${plain}\n"

[[ $EUID -ne 0 ]] && echo -e "${red}Please run as root!${plain}" && exit 1

arch() {
    case "$(uname -m)" in
        x86_64|amd64) echo 'amd64' ;;
        aarch64|arm64) echo 'arm64' ;;
        i*86|x86) echo '386' ;;
        armv7*) echo 'armv7' ;;
        armv6*) echo 'armv6' ;;
        armv5*) echo 'armv5' ;;
        s390x) echo 's390x' ;;
        *) echo -e "${red}Unsupported architecture!${plain}" && exit 1 ;;
    esac
}

ARCH=$(arch)
TARBALL="x-ui-linux-${ARCH}.tar.gz"

echo -e "${yellow}Detected architecture : ${ARCH}${plain}"
echo -e "${yellow}Looking for file     : ${TARBALL}${plain}\n"

if [[ ! -f "/root/${TARBALL}" ]]; then
    echo -e "${red}Error: ${TARBALL} not found in /root/${plain}"
    exit 1
fi

if [[ ! -f "/root/x-ui.sh" ]]; then
    echo -e "${red}Error: x-ui.sh not found in /root/${plain}"
    exit 1
fi

xui_folder="/usr/local/x-ui"
xui_service="/etc/systemd/system"

echo -e "${green}Starting offline installation...${plain}"

mkdir -p "${xui_folder}"
tar -xzf "/root/${TARBALL}" -C "${xui_folder}" --strip-components=1
chmod +x "${xui_folder}/x-ui"

cp "/root/x-ui.sh" /usr/bin/x-ui
chmod +x /usr/bin/x-ui

cat > "${xui_service}/x-ui.service" << SERVICE_EOF
[Unit]
Description=3X-UI Panel Service
After=network.target

[Service]
WorkingDirectory=${xui_folder}
ExecStart=${xui_folder}/x-ui run
Restart=always
RestartSec=3
LimitNOFILE=65535

[Install]
WantedBy=multi-user.target
SERVICE_EOF

systemctl daemon-reload
systemctl enable x-ui
systemctl start x-ui

echo -e "\n${green}========================================${plain}"
echo -e "${green}Installation completed successfully!${plain}"
echo -e "${green}========================================${plain}"
echo -e "Panel address : ${yellow}http://YOUR_SERVER_IP:2053/panel/${plain}"
echo -e "Default login : admin / admin"

echo -e "\nUseful commands:"
echo -e "   ${yellow}x-ui${plain}          → Open management menu"

sleep 2
if systemctl is-active --quiet x-ui; then
    echo -e "${green}Service is running successfully ✓${plain}"
else
    echo -e "${red}Service failed to start!${plain}"
fi
EOF
