FROM ubuntu:24.04

LABEL org.opencontainers.image.title="icecc-scheduler" \
      org.opencontainers.image.description="An icecream scheduler image based on Ubuntu" \
      org.opencontainers.image.authors="Carlo Barraco <carlobarraco@gmail.com>" \
      org.opencontainers.image.source="https://github.com/cbarraco/icecc-scheduler" \
      org.opencontainers.image.licenses="Apache-2.0"

ENV LANG=en_US.utf8

# The icecc package pulls in a full C++ toolchain we don't need for the
# scheduler, so extract just the scheduler binary from the .deb instead.
RUN apt-get update && \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
        liblzo2-2 libzstd1 libcap-ng0 libstdc++6 && \
    apt-get download icecc && \
    dpkg-deb -x icecc_*.deb /tmp/icecc && \
    mv /tmp/icecc/usr/sbin/icecc-scheduler /usr/sbin/icecc-scheduler && \
    chmod 755 /usr/sbin/icecc-scheduler && \
    rm -rf /tmp/icecc icecc_*.deb && \
    apt-get autoclean && \
    rm -rf \
        /var/lib/apt/lists/* \
        /var/tmp/* \
        /tmp/*

EXPOSE 8765/tcp
EXPOSE 8765/udp

ENTRYPOINT ["icecc-scheduler"]
CMD ["--port", "8765", "-vvv"]

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD pgrep -x icecc-scheduler || exit 1
