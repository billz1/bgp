FROM alpine:3.20

RUN apk add --no-cache \
    busybox \
    iproute2 \
    iputils \
    bash \
    bridge-utils \
    tcpdump

COPY entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

ENTRYPOINT ["/entrypoint.sh"]
