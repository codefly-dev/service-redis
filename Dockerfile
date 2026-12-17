# syntax=docker/dockerfile:1.7@sha256:a57df69d0ea827fb7266491f2813635de6f17269be881f696fbfdf2d83dda33e

ARG REDIS_IMAGE=redis:8.8.0-alpine@sha256:9d317178eceac8454a2284a9e6df2466b93c745529947f0cd42a0fa9609d7005
ARG SOURCE_DATE_EPOCH=0

ARG ALPINE_IMAGE=alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
FROM ${REDIS_IMAGE} AS redis

# Keep the upstream server, CLI and entrypoint at the same version as Nix.
# Alpine 3.23 lacks a fixed BusyBox on arm64. Supply the runtime libraries
# from a single patched Alpine branch for both architectures.
FROM ${ALPINE_IMAGE} AS runtime
COPY --from=redis /usr/local/ /usr/local/
ENV REDIS_VERSION=8.8.0
WORKDIR /data

RUN apk add --no-cache --upgrade \
    busybox=1.38.0-r9 \
    busybox-binsh=1.38.0-r9 \
    libcrypto3=3.5.10-r0 \
    libssl3=3.5.10-r0 \
    musl=1.2.6-r7 \
    musl-utils=1.2.6-r7 \
    libcap-ng=0.9.6-r0 \
    libeconf=0.8.8-r0 \
    libgcc=15.2.0-r9 \
    libstdc++=15.2.0-r9 \
    setpriv=2.42.4-r3 \
    ssl_client=1.38.0-r9 \
    zlib=1.4-r0 && \
    addgroup -g 1000 -S redis && \
    adduser -S -D -H -u 999 -G redis redis && \
    chown redis:redis /data && \
    sed -i -E 's/^([^:]*:[^:]*):[0-9]+:/\1::/' /etc/shadow && \
    rm -f /var/log/apk.log

LABEL org.opencontainers.image.source="https://github.com/codefly-dev/service-redis"

EXPOSE 6379
ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["redis-server"]
