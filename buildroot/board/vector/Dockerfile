# Build container for the WireOS Buildroot port.
# Usage:
#   docker build -t wireos-buildroot -f buildroot/board/vector/Dockerfile .
#   docker run --rm -v "$PWD:/work" -w /work wireos-buildroot buildroot/build.sh
FROM debian:trixie-slim

RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
	build-essential bc cpio rsync unzip wget curl git ca-certificates \
	python3 python3-pip patchelf file libssl-dev zlib1g-dev \
	&& rm -rf /var/lib/apt/lists/*

# Buildroot 2026.02 also wants a UTF-8 locale for systemd.
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends locales \
	&& localedef -i en_US -f UTF-8 en_US.UTF-8 \
	&& rm -rf /var/lib/apt/lists/*
ENV LANG=C.UTF-8
