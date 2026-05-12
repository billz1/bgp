#!/bin/sh
set -e

# Host 2 in the VXLAN L2 segment
ip link set lo up
ip link set eth0 up
ip addr flush dev eth0 || true
ip addr add 10.0.0.2/24 dev eth0

echo '[Host2] Ready:'
ip addr show eth0
