#!/bin/sh
set -e

# Router 2 - Static VXLAN endpoint
# Underlay: eth0 -> 192.168.12.2/24
# Host-facing: eth1 bridged into br0
# VXLAN: VNI 10, remote 192.168.12.1

ip link set lo up
ip link set eth0 up
ip link set eth1 up
ip addr flush dev eth0 || true
ip addr add 192.168.12.2/24 dev eth0

ip link del vxlan10 2>/dev/null || true
ip link del br0 2>/dev/null || true

ip link add br0 type bridge
ip link set br0 up

ip link add vxlan10 type vxlan id 10 local 192.168.12.2 remote 192.168.12.1 dstport 4789 dev eth0
ip link set vxlan10 up

ip link set eth1 master br0
ip link set vxlan10 master br0

echo '[Router2 static] Ready:'
ip addr show eth0
ip -d link show vxlan10
bridge link
bridge fdb show | grep -E 'vxlan10|eth1' || true
