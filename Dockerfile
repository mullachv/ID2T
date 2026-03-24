# ID2T — build from repository root after submodules are initialized:
#   git submodule update --init --recursive
#
# PCAP injection / Scapy often needs extra capabilities at run time, e.g.:
#   docker run --rm --cap-add=NET_RAW --cap-add=NET_ADMIN ...
# or --network host depending on your workflow.

# 22.04 ships GCC that still builds the bundled pybind11; 24.04 (GCC 14) fails on pybind11 headers.
FROM ubuntu:22.04

ENV DEBIAN_FRONTEND=noninteractive \
    LANG=C.UTF-8

RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    ca-certificates \
    cmake \
    git \
    pkg-config \
    python3 \
    python3-pip \
    python3.11 \
    python3.11-dev \
    python3.11-venv \
    libboost-dev \
    libcairo2-dev \
    libffi-dev \
    libpcap-dev \
    libsqlite3-dev \
    libssl-dev \
    ninja-build \
    sqlite3 \
    tcpdump \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /opt/id2t

COPY . .

# Fail fast if submodules were not checked out on the build host.
RUN test -f code_boost/src/libtins/CMakeLists.txt \
    && test -f code_boost/src/pybind11/CMakeLists.txt \
    && test -f code_boost/src/SQLiteCpp/CMakeLists.txt

RUN chmod +x build.sh resources/*.sh \
    && ./build.sh --non-interactive --full

ENTRYPOINT ["/opt/id2t/id2t"]
CMD ["--help"]
