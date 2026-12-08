# Litmus NVR — HA add-on image.
# Built on the HA Debian base using the same recipe as the standalone image:
# fetch the public release .deb and extract it (install scripts are not run).
# Base, build arguments and labels live here, not in build.yaml (deprecated — the Supervisor warns and the new builder does not
# read it; https://developers.home-assistant.io/blog/2026/04/02/builder-migration/). The base is published multi-arch
# (amd64 · arm64), so one FROM serves both; the Supervisor no longer passes BUILD_FROM (2026.04.0+).
FROM ghcr.io/home-assistant/base-debian:trixie

# Controller .deb to fetch (releases/litmus/litmus-nvr_<version>_<arch>.deb). CI reads it from this line.
ARG LITMUS_VERSION="2.10.0"

LABEL org.opencontainers.image.title="Litmus NVR" \
      org.opencontainers.image.source="https://github.com/grablo/litmus-hass-addons" \
      org.opencontainers.image.url="https://litmusnvr.com" \
      org.opencontainers.image.vendor="Grablo Inc." \
      org.opencontainers.image.licenses="LicenseRef-Proprietary"

ENV DEBIAN_FRONTEND=noninteractive \
    LD_LIBRARY_PATH=/usr/lib/litmus \
    GRABLO_CONTAINER=1 \
    S6_KEEP_ENV=1
# S6_KEEP_ENV=1: the HA base image runs the entrypoint under s6-overlay, which by
# default starts services with a BLANK environment. Without this, the Supervisor-
# injected SUPERVISOR_TOKEN never reaches litmus → add-on auto-auth (controller
# 1.20.0+) silently fails. Verified on a real HAOS VM. (s6-overlay README: if
# S6_KEEP_ENV is set, the whole supervision tree sees the original env vars.)

# Runtime dependencies (same set as litmus-docker/Dockerfile — keep in sync).
RUN apt-get update && apt-get install -y --no-install-recommends \
      vlc libvlc5 libxss1 libltdl7 libssh2-1 libcurl4 libatomic1 \
      libusb-1.0-0 libpq5 unixodbc libpulse0 libvulkan1 \
      pulseaudio pulseaudio-utils alsa-utils libharfbuzz0b libxml2 \
      libfreetype6 mosquitto ca-certificates curl \
      libxcursor1 libxinerama1 libxrandr2 libxi6 libwayland-cursor0 \
      libgstreamer1.0-0 libgstreamer-plugins-base1.0-0 \
      tzdata \
 && rm -rf /var/lib/apt/lists/*
# ★ tzdata(2.5.0 장치 시간대) — Supervisor 가 넣는 `TZ`(HA 의 시간대)를 읽으려면 zoneinfo 파일이 있어야 한다. 없으면 UTC 로 돌아
#   녹화 파일 이름·알림 시간대·스케줄이 HA 시간대와 어긋난다.
# ★ libxi6 는 2026-09-22 trixie 전환에서 **명시로 옮긴 것**이다. bullseye 에서는
#   다른 패키지의 전이 의존으로 딸려와 목록에 없어도 됐는데, trixie 에서 그 체인이
#   끊겨 `libXi.so.6 => not found` 가 났다(본체와 미디어 라이브러리 둘 다).
#   배포 중인 1.29.1(bullseye) 이미지는 미해결 0 건이라 이것은 전환이 만든 회귀다.
#   전이 의존에 기대면 베이스가 바뀔 때마다 같은 일이 난다 — 필요한 것은 적어 둔다.

# GPU user-space drivers (same block as litmus-docker/Dockerfile — keep in sync; Litmus 2.9.3+). config.yaml maps /dev/dri.
#   Vulkan (all arches): mesa-vulkan-drivers. Intel GPU compute for OpenVINO GPU (amd64): OpenCL ICD loader + Intel compute-runtime
#   standard (Gen12+) and legacy1 (Gen8–11) — ported verbatim from Frigate docker/main/install_deps.sh (dev, 2026-12-06), NPU and the
#   VA-API / QSV media stack left out.
RUN apt-get update && apt-get install -y --no-install-recommends mesa-vulkan-drivers ocl-icd-libopencl1 wget \
 && rm -rf /var/lib/apt/lists/*
RUN set -eux; \
    if [ "$(dpkg --print-architecture)" = "amd64" ]; then \
      mkdir -p /tmp/intel && cd /tmp/intel; \
      fetch() { wget -q "$1"; echo "$2  $(basename "$1")" | sha256sum -c -; }; \
      fetch https://github.com/intel/compute-runtime/releases/download/26.14.37833.4/libigdgmm12_22.9.0_amd64.deb 9d712f71c18baee076de9961dda71e8089291e1bd0deb5d649ab5ba5de114f97; \
      fetch https://github.com/intel/compute-runtime/releases/download/24.35.30872.36/intel-opencl-icd-legacy1_24.35.30872.36_amd64.deb bbe71e4f414259e06a10cde72c29a2bd78d41b2bb2f6f8463b1806797fe66e85; \
      fetch https://github.com/intel/compute-runtime/releases/download/24.35.30872.36/intel-level-zero-gpu-legacy1_1.5.30872.36_amd64.deb 40dfbd15ab62de036a00824b304a2aa1fa2d81ad60ef83da09cfe3c5a80c429f; \
      fetch https://github.com/intel/intel-graphics-compiler/releases/download/igc-1.0.17537.24/intel-igc-opencl_1.0.17537.24_amd64.deb dd016400f87fa2b6a9fa9fbcca7eb4a2629174a29de679709f9bec5cede88b0e; \
      fetch https://github.com/intel/intel-graphics-compiler/releases/download/igc-1.0.17537.24/intel-igc-core_1.0.17537.24_amd64.deb c1e1ecdfe2064c047c552651cfdcdafc504f2033afafba65654338b880048b67; \
      fetch https://github.com/intel/compute-runtime/releases/download/26.14.37833.4/intel-opencl-icd_26.14.37833.4-0_amd64.deb 2e15eeb4fe9c1bba467a655967373eec6a20dd04cc7159de53c359f17ab53e41; \
      fetch https://github.com/intel/compute-runtime/releases/download/26.14.37833.4/libze-intel-gpu1_26.14.37833.4-0_amd64.deb 34ce5791160d87ce6d54edb558a4030858ee1dad2afb067b9c5c58d4cde774c6; \
      fetch https://github.com/intel/intel-graphics-compiler/releases/download/v2.32.7/intel-igc-opencl-2_2.32.7+21184_amd64.deb 3c9bddbfe558279402bbeaabcf9c63b8de46b956b0ad9625415fd35dda53ad52; \
      fetch https://github.com/intel/intel-graphics-compiler/releases/download/v2.32.7/intel-igc-core-2_2.32.7+21184_amd64.deb 64e5230788e3a31e611e8d815a141b1facb91e5f0ef239233ef3f0614bfe3fd6; \
      fetch https://github.com/oneapi-src/level-zero/releases/download/v1.28.2/level-zero_1.28.2+u22.04_amd64.deb 9015a579abef960166f8e943858d5c81fd4199a960f07260c1da66038257effb; \
      dpkg -i libigdgmm12_22.9.0_amd64.deb; \
      apt-get update; dpkg -i *.deb || apt-get install -f -y --no-install-recommends; \
      cd / && rm -rf /tmp/intel /var/lib/apt/lists/*; \
    fi

RUN set -eux; \
    arch="$(dpkg --print-architecture)"; \
    curl -fsSL -o /tmp/litmus.deb "https://downloads.litmusnvr.com/releases/litmus/litmus-nvr_${LITMUS_VERSION}_${arch}.deb"; \
    dpkg-deb -x /tmp/litmus.deb /tmp/litmus-root; \
    cp -a /tmp/litmus-root/usr/bin/litmus /usr/bin/; \
    cp -a /tmp/litmus-root/usr/lib/litmus /usr/lib/; \
    cp -a /tmp/litmus-root/usr/share/litmus /usr/share/; \
    # License and copyright. Outside /data, so they always follow the image.
    cp -a /tmp/litmus-root/usr/share/doc/litmus /usr/share/doc/ 2>/dev/null || true; \
    # Image-owned copy: the entrypoint moves /usr/share/litmus onto /data (models, face DB) with `cp -an`, which never
    # overwrites — the local screen (www/spot), the default sounds (sounds), the message catalogs (locales/<code>.json) and the edition marker
    # (product.json) would stay at the first install's version. The entrypoint refreshes them from here on every start.
    mkdir -p /opt/litmus-image; \
    cp -a /tmp/litmus-root/usr/share/litmus/www /opt/litmus-image/www 2>/dev/null || true; \
    cp -a /tmp/litmus-root/usr/share/litmus/sounds /opt/litmus-image/sounds 2>/dev/null || true; \
    cp -a /tmp/litmus-root/usr/share/litmus/locales /opt/litmus-image/locales 2>/dev/null || true; \
    cp -a /tmp/litmus-root/usr/share/litmus/product.json /opt/litmus-image/product.json 2>/dev/null || true; \
    rm -rf /tmp/litmus.deb /tmp/litmus-root; \
    ldconfig /usr/lib/litmus

COPY rootfs/entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh \
 && chmod +x /entrypoint.sh /usr/bin/litmus/litmus

WORKDIR /usr/bin/litmus
CMD ["/entrypoint.sh"]
