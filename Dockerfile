FROM alpine:3.25

LABEL org.opencontainers.image.title="trouble" \
      org.opencontainers.image.description="Network and service troubleshooting toolbox for containers and Kubernetes" \
      org.opencontainers.image.source="https://github.com/alperen-selcuk/trouble"

# Stable v3.25 repos are the default. Tagged edge repos are added and used only
# for packages pinned with their tag:
#   @edge / @edgecommunity -> security fixes not yet backported to v3.25:
#     sqlite-libs      3.55.0+  CVE-2026-119586 (pulled in by python3)
#     perl-net-ssleay  2.00+    CVE-2026-92292
#     tshark, wireshark-common 5.0.1+ (CVE-2026-152830..152845); needs libxml2 2.15,
#       which in turn needs bind-libs/bind-tools rebuilt against it (same 9.20.30)
#     yq-go            4.54.3+  CVE-2026-97044, CVE-2026-97047
#   @testing -> packages that do not exist in stable (swaks)
# Drop a pin once v3.25 ships the fixed version (Trivy in CI will tell).
#
# CI passes a fresh CACHE_BUST on every run so the apk layer is never reused
# from cache and each build picks up the latest security updates.
ARG CACHE_BUST=local
RUN set -ex \
    && echo "cache bust: ${CACHE_BUST}" \
    && echo "@edge https://dl-cdn.alpinelinux.org/alpine/edge/main" >> /etc/apk/repositories \
    && echo "@edgecommunity https://dl-cdn.alpinelinux.org/alpine/edge/community" >> /etc/apk/repositories \
    && echo "@testing https://dl-cdn.alpinelinux.org/alpine/edge/testing" >> /etc/apk/repositories \
    && apk upgrade --no-cache \
    && apk add --no-cache \
    # security pins
    bind-libs@edge \
    bind-tools@edge \
    libxml2@edge \
    perl-net-ssleay@edge \
    sqlite-libs@edge \
    tshark@edgecommunity \
    wireshark-common@edgecommunity \
    yq-go@edgecommunity \
    yq-go-zsh-completion@edgecommunity \
    # base / shell
    bash \
    bat \
    ca-certificates \
    coreutils \
    file \
    fzf \
    git \
    jq \
    less \
    lsd \
    oh-my-zsh \
    tzdata \
    util-linux \
    vim \
    zsh \
    zsh-autosuggestions \
    # process / system
    htop \
    lsof \
    ltrace \
    procps-ng \
    strace \
    # network: L2-L4
    arp-scan \
    busybox-extras \
    conntrack-tools \
    ethtool \
    iftop \
    iperf3 \
    ipcalc \
    iproute2 \
    iputils \
    liboping \
    mtr \
    net-tools \
    netcat-openbsd \
    nftables \
    ngrep \
    nmap \
    nmap-nping \
    nmap-scripts \
    scapy \
    socat \
    tcpdump \
    tcptraceroute \
    traceroute \
    # network: DNS / DHCP / whois
    dhcping \
    doggo \
    drill \
    whois \
    # network: HTTP / TLS / ws / mail
    apache2-utils \
    curl \
    httpie \
    openssl \
    openssh-client \
    perl-io-socket-ssl \
    speedtest-cli \
    swaks@testing \
    websocat \
    xh \
    # monitoring / misc protocols
    gping \
    net-snmp-tools \
    # data stores / brokers
    kcat \
    mariadb-client \
    mongodb-tools \
    postgresql-client \
    valkey-cli \
    && ln -s /usr/bin/valkey-cli /usr/local/bin/redis-cli

USER root
WORKDIR /root
ENV HOSTNAME=trouble

COPY zshrc .zshrc
COPY motd motd

# Group-writable home so arbitrary-UID (gid 0) runtimes such as OpenShift work,
# and let gid 0 run dumpcap for tshark captures.
RUN chmod -R g=u /root \
    && chown root:root /usr/bin/dumpcap

# Running ZSH
CMD ["zsh"]
