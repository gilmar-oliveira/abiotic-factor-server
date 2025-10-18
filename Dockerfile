# Abiotic Factor Server - Ubuntu Ultra Otimizado
FROM ubuntu:24.04

# Instalar dependências e otimizar em uma única camada
RUN apt-get update && \
    dpkg --add-architecture i386 && \
    apt-get update && \
    echo steam steam/question select "I AGREE" | debconf-set-selections && \
    echo steam steam/license note '' | debconf-set-selections && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        wine64 \
        wine \
        lib32gcc-s1 \
        curl \
        ca-certificates && \
    # Instalar SteamCMD manualmente (mais confiável)
    mkdir -p /steamcmd && \
    cd /steamcmd && \
    curl -sqL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" | tar zxf - && \
    chmod +x steamcmd.sh && \
    # Limpeza controlada preservando Wine e SteamCMD
    apt-get clean && \
    apt-get autoremove -y && \
    rm -rf /var/lib/apt/lists/* /tmp/* /var/tmp/* && \
    rm -rf /usr/share/{man,doc,info} && \
    find /usr -name "*.pyc" -delete 2>/dev/null || true

# Configurar variáveis de ambiente otimizadas
ENV PATH="/steamcmd:/usr/bin:/bin:$PATH" \
    WINEARCH=win64 \
    WINEPREFIX=/root/.wine \
    UsePerfThreads=true \
    NoAsyncLoadingThread=true \
    AutoUpdate=true

WORKDIR /steamcmd

# Copiar e configurar script (otimizado)
COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["bash", "/entrypoint.sh"]