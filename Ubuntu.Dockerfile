# ARC-Runner-Image fuer Online-Karting-League
#
# Basis: offizielles Runner-Image (Ubuntu 24.04 "noble") Version 2.338.2 (sha256-6d0b2d80d80f143f77dcb676e50920100bbb547e39e883454d57f45ab8c31300).
# Darauf kommen die System-Pakete und Bibliotheken, die GitHub auf seinen
# ubuntu-24.04-Runnern installiert. Die Paketlisten stammen aus
# actions/runner-images: images/ubuntu/toolsets/toolset-2404.json
# (apt.vital_packages, apt.common_packages, apt.cmd_packages).
#
# NICHT enthalten (bewusst): Sprach-Toolchains und SDKs in mehreren Versionen
# (Node, Python-Versionen, Java, .NET, Go, Ruby, Android ...), Browser,
# Datenbanken. Die kommen per setup-*-Action oder als Service-Container.

FROM ghcr.io/actions/actions-runner:sha256-6d0b2d80d80f143f77dcb676e50920100bbb547e39e883454d57f45ab8c31300

USER root
ARG DEBIAN_FRONTEND=noninteractive
ENV LANG=C.UTF-8 LC_ALL=C.UTF-8

# ---------------------------------------------------------------------------
# 1) apt-Pakete wie auf den GitHub-hosted Runnern
# ---------------------------------------------------------------------------
# Weggelassen, weil im Container nutzlos: haveged, pollinate,
# systemd-coredump (brauchen systemd/Kernel-Zugriff), sphinxsearch (Server-Dienst).
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      `# apt.vital_packages` \
      bzip2 curl g++ gcc make jq tar unzip wget \
      `# apt.common_packages` \
      autoconf automake dbus dnsutils dpkg dpkg-dev fakeroot fonts-noto-color-emoji \
      gnupg2 iproute2 iputils-ping libyaml-dev libtool libssl-dev libicu-dev \
      libsqlite3-dev locales mercurial openssh-client p7zip-rar pkg-config \
      python-is-python3 rpm texinfo tk tzdata upx xvfb xz-utils zsync tree \
      `# apt.cmd_packages` \
      acl aria2 binutils bison brotli libnss3-tools coreutils file findutils flex \
      ftp lz4 m4 mediainfo netcat-openbsd net-tools p7zip-full parallel patchelf \
      pigz rsync shellcheck sqlite3 ssh sshpass sudo swig telnet time zip \
 && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# 2) Weitere Bibliotheken/Tools, die auf den Hosted-Runnern ueber andere
#    Install-Skripte landen
# ---------------------------------------------------------------------------
# - libatomic1: Pflicht fuer die offiziellen Node-Binaries (setup-node, exit 127)
# - Python 3 mit pip/venv (install-python.sh)
# - zstd, git-lfs
# - Laufzeit-Libs fuer Chromium/Electron/Playwright (kommen auf den Hosted-Runnern
#   mit Chrome/Firefox mit)
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      libatomic1 \
      python3 python3-dev python3-pip python3-venv \
      zstd git-lfs \
      libnss3 libnspr4 libatk1.0-0t64 libatk-bridge2.0-0t64 libcups2t64 libdrm2 \
      libxkbcommon0 libxcomposite1 libxdamage1 libxfixes3 libxrandr2 libgbm1 \
      libpango-1.0-0 libcairo2 libasound2t64 libgtk-3-0t64 libxss1 libxshmfence1 \
      libsecret-1-0 fonts-liberation xdg-utils \
 && printf '[global]\nbreak-system-packages = true\n' > /etc/pip.conf \
 && rm -rf /var/lib/apt/lists/*

# ---------------------------------------------------------------------------
# 3) GitHub CLI (gh) und yq (mikefarah), wie auf den Hosted-Runnern
# ---------------------------------------------------------------------------
RUN mkdir -p -m 755 /etc/apt/keyrings \
 && curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg \
      -o /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg \
 && echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
      > /etc/apt/sources.list.d/github-cli.list \
 && apt-get update \
 && apt-get install -y --no-install-recommends gh \
 && curl -fsSL -o /usr/bin/yq \
      "https://github.com/mikefarah/yq/releases/latest/download/yq_linux_$(dpkg --print-architecture)" \
 && chmod +x /usr/bin/yq \
 && rm -rf /var/lib/apt/lists/*

USER runner
