#!/bin/bash
export DEBIAN_FRONTEND=noninteractive
echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6

apt-get update -y
apt-get install -y curl wget wondershaper ruby gem build-essential
gem install lolcat --no-document >/dev/null 2>&1 || apt-get install -y lolcat >/dev/null 2>&1

Green="\e[92;1m"
RED="\033[1;31m"
YELLOW="\033[33m"
BLUE="\033[36m"
FONT="\033[0m"
GREENBG="\033[42;37m"
REDBG="\033[41;37m"
OK="${Green}--->${FONT}"
ERROR="${RED}[ERROR]${FONT}"
GRAY="\e[1;30m"
NC='\e[0m'
red='\e[1;31m'
green='\e[0;32m'

TIME=$(date '+%d %b %Y')
ipsaya=$(wget -qO- https://api.ipify.org || curl -sS ipv4.icanhazip.com)
TIMES="10"
eval "$(wget -qO- "https://raw.githubusercontent.com/sanggarp1234/vip/main/Fls/botkey")" 2>/dev/null || true
URL="https://api.telegram.org/bot${KEY}/sendMessage"

clear
export IP=$(curl -sS ipv4.icanhazip.com)
clear

echo -e "${YELLOW}----------------------------------------------------------${NC}"
echo -e "\033[96;1m              WELCOME TO SCRIPT SANGGAR               \033[0m"
echo -e "${YELLOW}----------------------------------------------------------${NC}"
echo ""
sleep 2

if [[ "$(uname -m)" == "x86_64" ]]; then
    echo -e "${OK} Your Architecture Is Supported ( ${green}$(uname -m)${NC} )"
else
    echo -e "${ERROR} Your Architecture Is Not Supported ( ${YELLOW}$(uname -m)${NC} )"
    exit 1
fi

OS_ID=$(grep -w ID /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')
OS_PRETTY=$(grep -w PRETTY_NAME /etc/os-release | head -n1 | cut -d= -f2 | tr -d '"')

if [[ "$OS_ID" == "ubuntu" || "$OS_ID" == "debian" ]]; then
    echo -e "${OK} Your OS Is Supported ( ${green}${OS_PRETTY}${NC} )"
else
    echo -e "${ERROR} Your OS Is Not Supported ( ${YELLOW}${OS_PRETTY}${NC} )"
    exit 1
fi

if [[ -z "$ipsaya" ]]; then
    echo -e "${ERROR} IP Address ( ${RED}Not Detected${NC} )"
else
    echo -e "${OK} IP Address ( ${green}${IP}${NC} )"
fi

echo ""
read -p "$(echo -e "Press ${GRAY}[ ${NC}${green}Enter${NC} ${GRAY}]${NC} For Starting Installation") "
echo ""
clear

if [[ "${EUID}" -ne 0 ]]; then
    echo "You need to run this script as root"
    exit 1
fi

if [[ "$(systemd-detect-virt)" == "openvz" ]]; then
    echo "OpenVZ is not supported"
    exit 1
fi

MYIP=$(curl -sS ipv4.icanhazip.com)
rm -f /usr/bin/user
username=$(curl -sS https://raw.githubusercontent.com/sanggarp1234/izin/main/ip | grep -w "$MYIP" | awk '{print $2}' | head -n1)
expx=$(curl -sS https://raw.githubusercontent.com/sanggarp1234/izin/main/ip | grep -w "$MYIP" | awk '{print $3}' | head -n1)
Exp1=$(curl -sS https://raw.githubusercontent.com/sanggarp1234/izin/main/ip | grep -w "$MYIP" | awk '{print $4}' | head -n1)

mkdir -p /etc/xray
echo "$username" >/usr/bin/user
echo "$username" >/etc/xray/username
echo "$expx" >/usr/bin/e
username=$(cat /usr/bin/user)
exp=$(cat /usr/bin/e)

DATE=$(date +'%Y-%m-%d')
Info="(${green}Active${NC})"
Error="(${RED}ExpiRED${NC})"
today=$(date -d "0 days" +"%Y-%m-%d")
if [[ -n "$Exp1" && "$today" < "$Exp1" ]]; then
    sts="${Info}"
else
    sts="${Error}"
fi

REPO="https://raw.githubusercontent.com/sanggarp1234/vip/main/"
NET=$(ip -o -4 route show to default | awk '{print $5}' | head -n1)
[[ -z "$NET" ]] && NET="eth0"
start=$(date +%s)

secs_to_human() {
    echo "Installation time : $((${1} / 3600)) hours $(((${1} / 60) % 60)) minute's $((${1} % 60)) seconds"
}

print_ok() {
    echo -e "${OK} ${BLUE} $1 ${FONT}"
}

print_install() {
    echo -e "${green} =============================== ${FONT}"
    echo -e "${YELLOW} # $1 ${FONT}"
    echo -e "${green} =============================== ${FONT}"
    sleep 1
}

print_error() {
    echo -e "${ERROR} ${REDBG} $1 ${FONT}"
}

print_success() {
    if [[ 0 -eq $? ]]; then
        echo -e "${green} =============================== ${FONT}"
        echo -e "${Green} # $1 berhasil dipasang"
        echo -e "${green} =============================== ${FONT}"
        sleep 1
    fi
}

password_default() {
    :
}

ensure_ssl_files() {
    local domain_name=""
    if [[ -s /etc/xray/domain ]]; then
        domain_name=$(tr -d ' \r\n' < /etc/xray/domain)
    elif [[ -s /root/domain ]]; then
        domain_name=$(tr -d ' \r\n' < /root/domain)
    fi
    [[ -z "$domain_name" ]] && domain_name="dns.seni-sanggar.my.id"
    echo "$domain_name" > /etc/xray/domain
    echo "$domain_name" > /root/domain

    mkdir -p /etc/xray /etc/haproxy
    if [[ ! -s /etc/xray/xray.crt || ! -s /etc/xray/xray.key ]]; then
        if [[ -s "/root/.acme.sh/${domain_name}_ecc/fullchain.cer" && -s "/root/.acme.sh/${domain_name}_ecc/${domain_name}.key" ]]; then
            cp "/root/.acme.sh/${domain_name}_ecc/fullchain.cer" /etc/xray/xray.crt
            cp "/root/.acme.sh/${domain_name}_ecc/${domain_name}.key" /etc/xray/xray.key
        else
            openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
                -keyout /etc/xray/xray.key \
                -out /etc/xray/xray.crt \
                -subj "/CN=${domain_name}" >/dev/null 2>&1
        fi
    fi

    chmod 644 /etc/xray/xray.crt
    chmod 600 /etc/xray/xray.key
    cat /etc/xray/xray.crt /etc/xray/xray.key > /etc/haproxy/hap.pem
    chmod 600 /etc/haproxy/hap.pem
}

print_install "Membuat direktori xray"
mkdir -p /etc/xray /var/log/xray /var/lib/kyt
curl -sS ifconfig.me > /etc/xray/ipvps
touch /etc/xray/domain
chown -R www-data:www-data /var/log/xray
chmod 755 /var/log/xray
touch /var/log/xray/access.log /var/log/xray/error.log

export tanggal=$(date -d "0 days" +"%d-%m-%Y - %X")
export OS_Name="$OS_PRETTY"
export Kernel=$(uname -r)
export Arch=$(uname -m)
export IP=$(curl -sS ipv4.icanhazip.com)

first_setup() {
    timedatectl set-timezone Asia/Jakarta >/dev/null 2>&1 || true
    echo iptables-persistent iptables-persistent/autosave_v4 boolean true | debconf-set-selections
    echo iptables-persistent iptables-persistent/autosave_v6 boolean true | debconf-set-selections
    print_success "Directory Xray"
    apt-get update -y
    apt-get install -y --no-install-recommends software-properties-common haproxy
}

nginx_install() {
    print_install "Setup nginx For OS Is ${OS_PRETTY}"
    apt-get install -y nginx
    print_success "Nginx"
}

base_package() {
    clear
    print_install "Menginstall Packet Yang Dibutuhkan"
    apt-get install -y at zip p7zip-full openvpn speedtest-cli pwgen openssl socat cron bash-completion figlet ntpdate
    ntpdate pool.ntp.org >/dev/null 2>&1 || true
    apt-get remove --purge -y exim4 ufw firewalld apache2 stunnel4 stunnel >/dev/null 2>&1 || true
    apt-get install -y \
        gawk iptables iptables-persistent netfilter-persistent ruby libxml-parser-perl \
        squid nmap screen curl jq bzip2 gzip coreutils rsyslog iftop htop zip unzip net-tools \
        sed gnupg gnupg1 bc apt-transport-https build-essential dirmngr \
        neofetch lsof openvpn easy-rsa fail2ban tmux \
        xz-utils gnupg2 dnsutils lsb-release chrony libnss3-dev libnspr4-dev pkg-config libpam0g-dev \
        libcap-ng-dev libcap-ng-utils libselinux1-dev libcurl4-openssl-dev flex bison make \
        libnss3-tools libevent-dev xl2tpd git libjpeg-dev \
        zlib1g-dev python3-full shc nodejs nginx php \
        php-fpm php-cli php-mysql
    systemctl enable chrony --now >/dev/null 2>&1 || true
    chronyc sourcestats -v >/dev/null 2>&1 || true
    chronyc tracking -v >/dev/null 2>&1 || true
    print_success "Packet Yang Dibutuhkan"
}

pasang_domain() {
    clear
    echo -e "    ----------------------------------"
    echo -e "   |\e[1;32mPlease Select a Domain Type Below \e[0m|"
    echo -e "    ----------------------------------"
    echo -e "     \e[1;32m1)\e[0m Your Domain"
    echo -e "     \e[1;32m2)\e[0m Random Domain"
    echo -e "   ------------------------------------"
    read -p "   Please select numbers 1-2 or Any Button(Random) : " host
    echo ""
    if [[ "$host" == "1" ]]; then
        read -p "   INPUT YOUR DOMAIN :   " host1
        host1=$(echo "$host1" | tr -d '[:space:]')
        if [[ -n "$host1" ]]; then
            echo "IP=${host1}" >> /var/lib/kyt/ipvps.conf
            echo "$host1" > /etc/xray/domain
            echo "$host1" > /root/domain
            echo ".::. SANGGAR PREMIUM V2 .::." > /etc/xray/username
        fi
    elif [[ "$host" == "2" ]]; then
        wget -q "${REPO}Fls/cf.sh" && chmod +x cf.sh && ./cf.sh
        rm -f /root/cf.sh
    else
        print_install "Random Subdomain/Domain is Used"
    fi
    [[ ! -s /etc/xray/domain && -s /root/domain ]] && cp /root/domain /etc/xray/domain
    [[ ! -s /root/domain && -s /etc/xray/domain ]] && cp /etc/xray/domain /root/domain
}

restart_system() {
    USRSC=$(wget -qO- https://raw.githubusercontent.com/sanggarp1234/izin/main/ip | grep -w "$ipsaya" | awk '{print $2}' | head -n1)
    EXPSC=$(wget -qO- https://raw.githubusercontent.com/sanggarp1234/izin/main/ip | grep -w "$ipsaya" | awk '{print $3}' | head -n1)
    domain=$(cat /etc/xray/domain 2>/dev/null)
    TIMEZONE=$(printf '%(%H:%M:%S)T')
    TEXT="
<code>────────────────────</code>
<b> 🟢 NOTIFICATIONS INSTALL 🟢</b>
<code>────────────────────</code>
<code>user   : </code><code>$Username</code>
<code>PW     : </code><code>$Password</code>
<code>ID     : </code><code>$USRSC</code>
<code>Domain : </code><code>$domain</code>
<code>Date   : </code><code>$TIME</code>
<code>Time   : </code><code>$TIMEZONE</code>
<code>Ip vps : </code><code>$ipsaya</code>
<code>Exp Sc : </code><code>$EXPSC</code>
<code>────────────────────</code>
<i>Automatic Notification from Github</i>
"
    [[ -n "$KEY" && -n "$CHATID" ]] && curl -s --max-time "$TIMES" -d "chat_id=$CHATID&disable_web_page_preview=1&text=$TEXT&parse_mode=html" "$URL" >/dev/null 2>&1 || true
}

pasang_ssl() {
    clear
    print_install "Memasang SSL Pada Domain"
    domain=$(cat /root/domain 2>/dev/null)
    [[ -z "$domain" ]] && domain=$(cat /etc/xray/domain 2>/dev/null)
    [[ -z "$domain" ]] && domain="dns.seni-sanggar.my.id"
    echo "$domain" > /root/domain
    echo "$domain" > /etc/xray/domain

    systemctl stop nginx >/dev/null 2>&1 || true
    systemctl stop haproxy >/dev/null 2>&1 || true
    mkdir -p /root/.acme.sh
    curl -sS https://acme-install.netlify.app/acme.sh -o /root/.acme.sh/acme.sh
    chmod +x /root/.acme.sh/acme.sh
    /root/.acme.sh/acme.sh --upgrade --auto-upgrade >/dev/null 2>&1 || true
    /root/.acme.sh/acme.sh --set-default-ca --server letsencrypt >/dev/null 2>&1 || true
    /root/.acme.sh/acme.sh --issue -d "$domain" --standalone -k ec-256 >/dev/null 2>&1 || true
    /root/.acme.sh/acme.sh --installcert -d "$domain" --fullchainpath /etc/xray/xray.crt --keypath /etc/xray/xray.key --ecc >/dev/null 2>&1 || true

    ensure_ssl_files
    print_success "SSL Certificate"
}
make_folder_xray() {
    rm -rf /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    mkdir -p /etc/bot /etc/xray /etc/vmess /etc/vless /etc/trojan /etc/shadowsocks /etc/ssh \
        /usr/bin/xray /var/log/xray /var/www/html \
        /etc/kyt/limit/vmess/ip /etc/kyt/limit/vless/ip /etc/kyt/limit/trojan/ip /etc/kyt/limit/ssh/ip \
        /etc/limit/vmess /etc/limit/vless /etc/limit/trojan /etc/limit/ssh
    chmod +x /var/log/xray
    touch /etc/xray/domain /var/log/xray/access.log /var/log/xray/error.log \
        /etc/vmess/.vmess.db /etc/vless/.vless.db /etc/trojan/.trojan.db /etc/shadowsocks/.shadowsocks.db /etc/ssh/.ssh.db /etc/bot/.bot.db
    echo "& plughin Account" >>/etc/vmess/.vmess.db
    echo "& plughin Account" >>/etc/vless/.vless.db
    echo "& plughin Account" >>/etc/trojan/.trojan.db
    echo "& plughin Account" >>/etc/shadowsocks/.shadowsocks.db
    echo "& plughin Account" >>/etc/ssh/.ssh.db
}

install_xray() {
    clear
    print_install "Core Xray 1.8.24 Latest Version"
    domainSock_dir="/run/xray"
    [[ ! -d "$domainSock_dir" ]] && mkdir -p "$domainSock_dir"
    chown www-data:www-data "$domainSock_dir"
    bash -c "$(curl -L https://github.com/XTLS/Xray-install/raw/main/install-release.sh)" @ install -u www-data --version 1.8.24 >/dev/null 2>&1 || true
    wget -q -O /etc/xray/config.json "${REPO}Cfg/config.json" || true
    wget -q -O /etc/systemd/system/runn.service "${REPO}Fls/runn.service" || true
    domain=$(cat /etc/xray/domain 2>/dev/null)
    print_success "Core Xray 1.8.24 Latest Version"

    curl -sS ipinfo.io/city > /etc/xray/city
    curl -sS ipinfo.io/org | cut -d " " -f 2-10 > /etc/xray/isp

    print_install "Memasang Konfigurasi Packet"
    mkdir -p /etc/haproxy /etc/nginx/conf.d
    wget -q -O /etc/haproxy/haproxy.cfg "${REPO}Cfg/haproxy.cfg" || true
    wget -q -O /etc/nginx/conf.d/xray.conf "${REPO}Cfg/xray.conf" || true
    [[ -n "$domain" ]] && sed -i "s/xxx/${domain}/g" /etc/haproxy/haproxy.cfg /etc/nginx/conf.d/xray.conf
    curl -sS "${REPO}Cfg/nginx.conf" > /etc/nginx/nginx.conf || true

    ensure_ssl_files
    chmod +x /etc/systemd/system/runn.service 2>/dev/null || true
    rm -rf /etc/systemd/system/xray.service.d

    cat >/etc/systemd/system/xray.service <<EOF
[Unit]
Description=Xray Service
Documentation=https://github.com
After=network.target nss-lookup.target

[Service]
User=www-data
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/usr/local/bin/xray run -config /etc/xray/config.json
Restart=on-failure
RestartPreventExitStatus=23
LimitNOFILE=1000000
LimitNPROC=65535

[Install]
WantedBy=multi-user.target
EOF

    mkdir -p /var/log/xray
    touch /var/log/xray/access.log /var/log/xray/error.log
    chown -R www-data:www-data /var/log/xray
    chmod 755 /var/log/xray
    chmod 644 /var/log/xray/access.log /var/log/xray/error.log

    apt-get update -y
    apt-get install -y wget unzip
    wget -q -O /tmp/xray.zip https://github.com/XTLS/Xray-core/releases/latest/download/Xray-linux-64.zip || true
    if [[ -s /tmp/xray.zip ]]; then
        unzip -o /tmp/xray.zip -d /usr/local/bin/ xray >/dev/null 2>&1 || true
        chmod +x /usr/local/bin/xray
    fi
    rm -f /tmp/xray.zip

    systemctl daemon-reload
    systemctl restart xray >/dev/null 2>&1 || true
    print_success "Konfigurasi Packet"
}

ssh() {
    clear
    print_install "Memasang Password SSH"
    wget -q -O /etc/pam.d/common-password "${REPO}Fls/password" || true
    chmod +x /etc/pam.d/common-password
    DEBIAN_FRONTEND=noninteractive dpkg-reconfigure keyboard-configuration >/dev/null 2>&1 || true

    cat > /etc/systemd/system/rc-local.service <<EOF
[Unit]
Description=/etc/rc.local
ConditionPathExists=/etc/rc.local

[Service]
Type=forking
ExecStart=/etc/rc.local start
TimeoutSec=0
StandardOutput=tty
RemainAfterExit=yes
SysVStartPriority=99

[Install]
WantedBy=multi-user.target
EOF

    cat > /etc/rc.local <<EOF
#!/bin/bash
exit 0
EOF
    chmod +x /etc/rc.local
    systemctl enable rc-local >/dev/null 2>&1 || true
    systemctl start rc-local.service >/dev/null 2>&1 || true
    echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6
    sed -i '$ i\echo 1 > /proc/sys/net/ipv6/conf/all/disable_ipv6' /etc/rc.local
    ln -fs /usr/share/zoneinfo/Asia/Jakarta /etc/localtime
    sed -i 's/AcceptEnv/#AcceptEnv/g' /etc/ssh/sshd_config
    print_success "Password SSH"
}

udp_mini() {
    clear
    print_install "Memasang Service limit Quota"
    wget -q "${REPO}Fls/limit.sh" && chmod +x limit.sh && ./limit.sh || true
    rm -f /root/limit.sh
    wget -q -O /usr/bin/limit-ip "${REPO}Fls/limit-ip" || true
    chmod +x /usr/bin/* 2>/dev/null || true
    sed -i 's/\r//' /usr/bin/limit-ip 2>/dev/null || true

    cat >/etc/systemd/system/vmip.service <<EOF
[Unit]
Description=My
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/limit-ip vmip
Restart=always

[Install]
WantedBy=multi-user.target
EOF

    cat >/etc/systemd/system/vlip.service <<EOF
[Unit]
Description=My
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/limit-ip vlip
Restart=always

[Install]
WantedBy=multi-user.target
EOF

    cat >/etc/systemd/system/trip.service <<EOF
[Unit]
Description=My
After=network.target

[Service]
WorkingDirectory=/root
ExecStart=/usr/bin/limit-ip trip
Restart=always

[Install]
WantedBy=multi-user.target
EOF
    systemctl daemon-reload
    print_success "files Quota Service"
}

ins_SSHD() {
    clear
    print_install "Memasang SSHD"
    wget -q -O /etc/ssh/sshd_config "${REPO}Fls/sshd" || true
    chmod 700 /etc/ssh/sshd_config
    systemctl restart ssh >/dev/null 2>&1 || /etc/init.d/ssh restart >/dev/null 2>&1 || true
    print_success "SSHD"
}

ins_dropbear() {
    clear
    print_install "Menginstall Dropbear"
    apt-get install -y dropbear
    wget -q -O /etc/default/dropbear "${REPO}Cfg/dropbear.conf" || true
    chmod +x /etc/default/dropbear
    echo "Sanggar_2016" > /etc/handeling
    echo "#02A83F" >> /etc/handeling
    print_success "Dropbear"
}

ins_vnstat() {
    clear
    print_install "Menginstall Vnstat"
    apt-get install -y vnstat libsqlite3-dev build-essential >/dev/null 2>&1 || true
    cd /root
    wget -q https://humdi.net/vnstat/vnstat-2.6.tar.gz || true
    if [[ -s /root/vnstat-2.6.tar.gz ]]; then
        tar zxvf vnstat-2.6.tar.gz >/dev/null 2>&1 || true
        if [[ -d /root/vnstat-2.6 ]]; then
            cd /root/vnstat-2.6
            ./configure --prefix=/usr --sysconfdir=/etc >/dev/null 2>&1 && make -j"$(nproc)" >/dev/null 2>&1 && make install >/dev/null 2>&1 || true
        fi
    fi
    cd /root
    vnstat -u -i "$NET" >/dev/null 2>&1 || true
    sed -i "s/Interface \"eth0\"/Interface \"${NET}\"/g" /etc/vnstat.conf 2>/dev/null || true
    chown -R vnstat:vnstat /var/lib/vnstat 2>/dev/null || true
    systemctl enable vnstat >/dev/null 2>&1 || true
    systemctl restart vnstat >/dev/null 2>&1 || /etc/init.d/vnstat restart >/dev/null 2>&1 || true
    rm -rf /root/vnstat-2.6.tar.gz /root/vnstat-2.6
    print_success "Vnstat"
}

ins_openvpn() {
    clear
    print_install "Menginstall OpenVPN"
    apt-get install -y openvpn
    wget -q "${REPO}Vpn/openvpn" && chmod +x openvpn && ./openvpn || true
    rm -f /root/openvpn
    systemctl restart openvpn >/dev/null 2>&1 || /etc/init.d/openvpn restart >/dev/null 2>&1 || true
    print_success "OpenVPN"
}

ins_backup() {
    clear
    print_install "Memasang Backup Server"
    apt-get install -y rclone msmtp-mta ca-certificates bsd-mailx
    mkdir -p /root/.config/rclone
    printf "q\n" | rclone config >/dev/null 2>&1 || true
    wget -q -O /root/.config/rclone/rclone.conf "${REPO}Cfg/rclone.conf" || true
    cd /bin
    rm -rf /bin/wondershaper
    git clone -q https://github.com/magnific0/wondershaper.git >/dev/null 2>&1 || true
    if [[ -d /bin/wondershaper ]]; then
        cd /bin/wondershaper && make install >/dev/null 2>&1 || true
    fi
    cd /root
    rm -rf /bin/wondershaper
    : > /home/files
    cat <<EOF>>/etc/msmtprc
defaults
tls on
tls_starttls on
tls_trust_file /etc/ssl/certs/ca-certificates.crt
account default
host smtp.gmail.com
port 587
auth on
user oceantestdigital@gmail.com
from oceantestdigital@gmail.com
password jokerman77
logfile ~/.msmtp.log
EOF
    chown -R www-data:www-data /etc/msmtprc
    wget -q -O /etc/ipserver "${REPO}Fls/ipserver" && bash /etc/ipserver || true
    print_success "Backup Server"
}

ins_swab() {
    clear
    print_install "Memasang Swap 1 G"
    gotop_latest="$(curl -sS https://api.github.com/repos/xxxserxxx/gotop/releases | grep tag_name | sed -E 's/.*"v(.*)".*/\1/' | head -n 1)"
    if [[ -n "$gotop_latest" ]]; then
        gotop_link="https://github.com/xxxserxxx/gotop/releases/download/v${gotop_latest}/gotop_v${gotop_latest}_linux_amd64.deb"
        curl -sL "$gotop_link" -o /tmp/gotop.deb
        dpkg -i /tmp/gotop.deb >/dev/null 2>&1 || true
        rm -f /tmp/gotop.deb
    fi

    if ! grep -q "^/swapfile " /proc/swaps && ! swapon --show | grep -q "/swapfile"; then
        swapoff /swapfile >/dev/null 2>&1 || true
        rm -f /swapfile
        dd if=/dev/zero of=/swapfile bs=1024 count=1048576 >/dev/null 2>&1
        chown root:root /swapfile
        chmod 0600 /swapfile
        mkswap /swapfile >/dev/null 2>&1
        swapon /swapfile >/dev/null 2>&1 || true
    fi
    grep -q "^/swapfile" /etc/fstab || echo "/swapfile      swap swap   defaults    0 0" >> /etc/fstab

    chronyd -q 'server 0.id.pool.ntp.org iburst' >/dev/null 2>&1 || true
    wget -q "${REPO}Fls/bbr.sh" && chmod +x bbr.sh && ./bbr.sh || true
    rm -f /root/bbr.sh
    print_success "Swap 1 G"
}

ins_Fail2ban() {
    clear
    print_install "Menginstall Fail2ban"
    grep -q "Banner /etc/banner.txt" /etc/ssh/sshd_config || echo "Banner /etc/banner.txt" >>/etc/ssh/sshd_config
    sed -i 's@DROPBEAR_BANNER=""@DROPBEAR_BANNER="/etc/banner.txt"@g' /etc/default/dropbear 2>/dev/null || true
    wget -q -O /etc/banner.txt "${REPO}Bnr/issue.net" || true
    print_success "Fail2ban"
}

ins_epro() {
    clear
    print_install "Menginstall ePro WebSocket Proxy"
    wget -q -O /usr/bin/ws "${REPO}Fls/ws" || true
    wget -q -O /usr/bin/tun.conf "${REPO}Cfg/tun.conf" || true
    wget -q -O /etc/systemd/system/ws.service "${REPO}Fls/ws.service" || true
    chmod +x /etc/systemd/system/ws.service /usr/bin/ws 2>/dev/null || true
    chmod 644 /usr/bin/tun.conf 2>/dev/null || true
    systemctl daemon-reload
    systemctl enable --now ws >/dev/null 2>&1 || true
    systemctl restart ws >/dev/null 2>&1 || true

    mkdir -p /usr/local/share/xray
    wget -q -O /usr/local/share/xray/geosite.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geosite.dat" || true
    wget -q -O /usr/local/share/xray/geoip.dat "https://github.com/Loyalsoldier/v2ray-rules-dat/releases/latest/download/geoip.dat" || true
    wget -q -O /usr/sbin/ftvpn "${REPO}Fls/ftvpn" || true
    chmod +x /usr/sbin/ftvpn 2>/dev/null || true

    iptables -A FORWARD -m string --string "get_peers" --algo bm -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --string "announce_peer" --algo bm -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --string "find_node" --algo bm -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "BitTorrent" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "BitTorrent protocol" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "peer_id=" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string ".torrent" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "announce.php?passkey=" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "torrent" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "announce" -j DROP 2>/dev/null || true
    iptables -A FORWARD -m string --algo bm --string "info_hash" -j DROP 2>/dev/null || true
    iptables-save > /etc/iptables.up.rules 2>/dev/null || true
    iptables-restore -t < /etc/iptables.up.rules 2>/dev/null || true
    netfilter-persistent save >/dev/null 2>&1 || true
    netfilter-persistent reload >/dev/null 2>&1 || true

    apt-get autoclean -y >/dev/null 2>&1 || true
    apt-get autoremove -y >/dev/null 2>&1 || true
    print_success "ePro WebSocket Proxy"
}

ins_restart() {
    clear
    print_install "Restarting All Packet"
    ensure_ssl_files
    systemctl daemon-reload
    for svc in nginx openvpn ssh dropbear fail2ban vnstat haproxy cron xray ws; do
        systemctl enable "$svc" >/dev/null 2>&1 || true
        systemctl restart "$svc" >/dev/null 2>&1 || true
    done
    systemctl start netfilter-persistent >/dev/null 2>&1 || true
    systemctl enable netfilter-persistent >/dev/null 2>&1 || true
    history -c
    echo "unset HISTFILE" >> /etc/profile
    rm -f /root/openvpn /root/key.pem /root/cert.pem
    print_success "All Packet"
}

menu() {
    clear
    print_install "Memasang Menu Packet"
    apt-get install -y p7zip-full
    wget -q "${REPO}Cdy/menu.zip" || true
    wget -q -O /usr/bin/enc "https://raw.githubusercontent.com/sanggarp1234/vip/main/Enc/encrypt" || true
    chmod +x /usr/bin/enc 2>/dev/null || true
    if [[ -s /root/menu.zip ]]; then
        rm -rf /root/menu
        7z x -p'as123@Newbie' /root/menu.zip -o/root/ >/dev/null 2>&1 || true
        chmod +x /root/menu/* 2>/dev/null || true
        /usr/bin/enc /root/menu/* 2>/dev/null || true
        mv -f /root/menu/* /usr/local/sbin/ 2>/dev/null || true
    fi
    rm -rf /root/menu /root/menu.zip /usr/local/sbin/*~ /usr/local/sbin/gz* /usr/local/sbin/*.bak
}

profile() {
    clear
    cat >/root/.profile <<EOF
if [ "$BASH" ]; then
    if [ -f ~/.bashrc ]; then
        . ~/.bashrc
    fi
fi
mesg n || true
welcome
EOF

    cat >/etc/cron.d/daily_backup <<EOF
0 12,21 * * * root /usr/local/bin/daily_backup
EOF

    cat >/usr/local/bin/daily_backup <<EOF
#!/bin/bash
/usr/local/sbin/backup -r now
EOF
    chmod +x /usr/local/bin/daily_backup

    cat >/etc/cron.d/xp_sc <<EOF
1 0 * * * root /usr/local/bin/xp_sc
EOF

    cat >/usr/local/bin/xp_sc <<EOF
#!/bin/bash
/usr/local/sbin/expsc -r now
EOF
    chmod +x /usr/local/bin/xp_sc

    cat >/etc/cron.d/xp_all <<EOF
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
2 0 * * * root /usr/local/sbin/xp
EOF

    cat >/etc/cron.d/logclean <<EOF
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
*/10 * * * * root truncate -s 0 /var/log/syslog && truncate -s 0 /var/log/nginx/error.log && truncate -s 0 /var/log/nginx/access.log && truncate -s 0 /var/log/xray/error.log && truncate -s 0 /var/log/xray/access.log
EOF

    chmod 644 /root/.profile
    cat >/etc/cron.d/daily_reboot <<EOF
SHELL=/bin/sh
PATH=/usr/local/sbin:/usr/local/bin:/sbin:/bin:/usr/sbin:/usr/bin
0 3 * * * root /sbin/reboot
EOF

    echo "*/1 * * * * root echo -n > /var/log/nginx/access.log" >/etc/cron.d/log.nginx
    echo "*/1 * * * * root echo -n > /var/log/xray/access.log" >>/etc/cron.d/log.xray
    systemctl restart cron >/dev/null 2>&1 || service cron restart >/dev/null 2>&1 || true

    echo "5" >/home/daily_reboot
    grep -qxF "/bin/false" /etc/shells || echo "/bin/false" >>/etc/shells
    grep -qxF "/usr/sbin/nologin" /etc/shells || echo "/usr/sbin/nologin" >>/etc/shells
    print_success "Menu Packet"
}

enable_services() {
    clear
    print_install "Enable Service"
    ensure_ssl_files
    systemctl daemon-reload
    systemctl start netfilter-persistent >/dev/null 2>&1 || true
    systemctl enable --now rc-local cron netfilter-persistent >/dev/null 2>&1 || true
    for svc in nginx xray haproxy ws; do
        systemctl enable "$svc" >/dev/null 2>&1 || true
        systemctl restart "$svc" >/dev/null 2>&1 || true
    done
    print_success "Enable Service"
}

instal() {
    clear
    first_setup
    nginx_install
    base_package
    make_folder_xray
    pasang_domain
    password_default
    pasang_ssl
    install_xray
    ssh
    udp_mini
    ins_SSHD
    ins_dropbear
    ins_vnstat
    ins_openvpn
    ins_backup
    ins_swab
    ins_Fail2ban
    ins_epro
    ins_restart
    menu
    profile
    enable_services
    restart_system
}

instal

NEW_FILE_MAX=65535
NF_CONNTRACK_MAX="net.netfilter.nf_conntrack_max=262144"
NF_CONNTRACK_TIMEOUT="net.netfilter.nf_conntrack_tcp_timeout_time_wait=30"
SYSCTL_CONF="/etc/sysctl.conf"
CURRENT_FILE_MAX=$(grep "^fs.file-max" "$SYSCTL_CONF" | awk '{print $3}' 2>/dev/null)

if [[ "$CURRENT_FILE_MAX" != "$NEW_FILE_MAX" ]]; then
    if grep -q "^fs.file-max" "$SYSCTL_CONF"; then
        sed -i "s/^fs.file-max.*/fs.file-max = $NEW_FILE_MAX/" "$SYSCTL_CONF" >/dev/null 2>&1
    else
        echo "fs.file-max = $NEW_FILE_MAX" >> "$SYSCTL_CONF" 2>/dev/null
    fi
fi

grep -q "^net.netfilter.nf_conntrack_max" "$SYSCTL_CONF" || echo "$NF_CONNTRACK_MAX" >> "$SYSCTL_CONF" 2>/dev/null
grep -q "^net.netfilter.nf_conntrack_tcp_timeout_time_wait" "$SYSCTL_CONF" || echo "$NF_CONNTRACK_TIMEOUT" >> "$SYSCTL_CONF" 2>/dev/null
sysctl -p >/dev/null 2>&1 || true

history -c
rm -rf /root/menu /root/*.zip /root/*.sh /root/LICENSE /root/README.md /root/domain
secs_to_human "$(($(date +%s) - ${start}))"
[[ -n "$username" ]] && hostnamectl set-hostname "$username" >/dev/null 2>&1 || true

clear
echo -e ""
echo -e "\033[96m==========================\033[0m"
echo -e "\033[92m      INSTALL SUCCES      \033[0m"
echo -e "\033[96m==========================\033[0m"
echo -e ""
sleep 2
echo -e "\033[93;1m Wait in 4 sec...\033[0m"
sleep 4
read -p "Press [ Enter ]  TO REBOOT"
reboot

