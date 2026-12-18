# syntax=docker/dockerfile:1.7@sha256:a57df69d0ea827fb7266491f2813635de6f17269be881f696fbfdf2d83dda33e

ARG REDIS_IMAGE=redis:8.8.0-alpine@sha256:9d317178eceac8454a2284a9e6df2466b93c745529947f0cd42a0fa9609d7005
ARG SOURCE_DATE_EPOCH=0

ARG ALPINE_IMAGE=alpine:3.25@sha256:deacde40308b959536d03736c06b3d40e090189155a25fe244ec5c606cf9dc2e
FROM ${REDIS_IMAGE} AS redis

# Keep the upstream server, CLI and entrypoint at the same version as Nix.
FROM ${ALPINE_IMAGE} AS runtime
COPY --from=redis /usr/local/ /usr/local/
ENV REDIS_VERSION=8.8.0
WORKDIR /data

# Install the entrypoint utilities before replacing /bin/sh: the shell
# registration hook needs add-shell from the base during installation.
RUN apk add --no-cache --upgrade \
    acl-libs=2.3.2-r1 \
    coreutils-env=9.11-r3 \
    coreutils-fmt=9.11-r3 \
    coreutils-sha512sum=9.11-r3 \
    coreutils=9.11-r3 \
    findutils=4.11.0-r2 \
    gawk=5.3.2-r2 \
    grep=3.12-r0 \
    libattr=2.5.2-r2 \
    libncursesw=6.6_p20261114-r0 \
    ncurses-terminfo-base=6.6_p20261114-r0 \
    oils-for-unix=0.37.0-r0 \
    pcre2=10.49-r0 \
    readline=8.3.3-r1 \
    sed=4.10-r0 \
    skalibs-libs=2.16.0.0-r0 \
    utmps-libs=0.1.3.4-r1 \
    libcrypto3=3.5.10-r0 \
    libssl3=3.5.10-r0 \
    musl=1.2.6-r7 \
    musl-utils=1.2.6-r7 \
    libcap-ng=0.9.6-r0 \
    libeconf=0.8.8-r0 \
    libgcc=15.2.0-r9 \
    libstdc++=15.2.0-r9 \
    setpriv=2.42.4-r3 \
    zlib=1.4-r0 && \
    addgroup -g 1000 -S redis && \
    adduser -S -D -H -u 999 -G redis redis && \
    chown redis:redis /data && \
    sed -i -E 's/^([^:]*:[^:]*):[0-9]+:/\1::/' /etc/shadow && \
    apk add --no-cache oils-for-unix-binsh=0.37.0-r0 '!busybox' '!busybox-binsh' '!ssl_client' && \
    test ! -e /bin/busybox && \
    rm -f /var/log/apk.log

LABEL org.opencontainers.image.source="https://github.com/codefly-dev/service-redis"

ENTRYPOINT ["docker-entrypoint.sh"]
CMD ["redis-server"]
