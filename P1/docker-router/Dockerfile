FROM debian:12-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y \
    frr \
    frr-pythontools \
    iproute2 \
    iputils-ping \
    tcpdump \
    busybox \
    net-tools \
    procps \
    telnet \
    vim \
    && rm -rf /var/lib/apt/lists/*

COPY frr/daemons /etc/frr/daemons
COPY frr/frr.conf /etc/frr/frr.conf
COPY frr/vtysh.conf /etc/frr/vtysh.conf
COPY entrypoint.sh /entrypoint.sh
COPY ps /usr/local/bin/ps

RUN chmod +x /entrypoint.sh /usr/local/bin/ps && \
    chown frr:frr /etc/frr/frr.conf /etc/frr/vtysh.conf /etc/frr/daemons

ENTRYPOINT ["/entrypoint.sh"]
