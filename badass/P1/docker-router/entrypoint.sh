#!/bin/sh
set -e

# No default IP configuration in the image
# Interfaces will be configured manually inside GNS3/containers

mkdir -p /var/run/frr
chown -R frr:frr /var/run/frr /etc/frr

# Enable loopback only
ip link set lo up

# Start FRR services
/usr/lib/frr/frrinit.sh start

echo "FRR router started."
echo "Available daemons: zebra bgpd ospfd isisd"
echo "Use 'vtysh' to enter FRR CLI."

exec /bin/sh
