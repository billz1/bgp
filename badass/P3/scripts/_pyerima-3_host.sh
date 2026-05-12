#!/bin/sh
ip link set eth0 up
ip addr add 192.168.10.13/24 dev eth0
ip addr show eth0
