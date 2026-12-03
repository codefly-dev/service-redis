# syntax=docker/dockerfile:1.7@sha256:a57df69d0ea827fb7266491f2813635de6f17269be881f696fbfdf2d83dda33e

ARG REDIS_IMAGE=redis:8.8.0-alpine@sha256:9d317178eceac8454a2284a9e6df2466b93c745529947f0cd42a0fa9609d7005
ARG SOURCE_DATE_EPOCH=0

FROM ${REDIS_IMAGE} AS runtime

# --upgrade also upgrades each named package's dependencies, so every package
# this transaction changes is named at its exact version: musl floated with the
# Alpine index before it was named here, and musl-utils and zlib stayed at the
# base's vulnerable revisions (CVE-2026-107891 in musl/musl-utils 1.2.5-r23,
# CVE-2026-85091 in zlib 1.3.2-r0), which consumers' image scans block.
# busybox, busybox-binsh and ssl_client are named for the same reason: the base
# ships them at 1.37.0-r30, which carries CVE-2026-140044.
#
# Upgrading busybox runs its post-upgrade script, which adds the klogd account,
# and adduser stamps /etc/shadow with the day it ran (days since the epoch).
# Left there, the image digest would change at every UTC midnight and the lock
# could never hold. The sed clears that field for every account, which is how
# the Alpine base records its own (no password ageing); the redis account's
# value came with the base and was constant, and is cleared with the rest so
# no account a package script adds later can bring the date back.
RUN apk add --no-cache --upgrade \
    busybox=1.37.0-r31 \
    busybox-binsh=1.37.0-r31 \
    libcrypto3=3.5.10-r0 \
    libssl3=3.5.10-r0 \
    musl=1.2.5-r24 \
    musl-utils=1.2.5-r24 \
    setpriv=2.41.6-r1 \
    ssl_client=1.37.0-r31 \
    zlib=1.4-r0 && \
    sed -i -E 's/^([^:]*:[^:]*):[0-9]+:/\1::/' /etc/shadow && \
    rm -f /var/log/apk.log

LABEL org.opencontainers.image.source="https://github.com/codefly-dev/service-redis"
