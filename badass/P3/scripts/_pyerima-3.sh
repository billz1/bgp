#!/bin/sh
# leaf / VTEP with local host
ip link set lo up
ip addr add 1.1.1.3/32 dev lo
ip addr add 10.0.13.2/30 dev eth0
ip link set eth0 up
ip link set eth1 up

ip link add br0 type bridge
ip link set br0 up
ip link set eth1 master br0

ip link add vxlan10 type vxlan id 10 local 1.1.1.3 dstport 4789 nolearning
ip link set vxlan10 up
ip link set vxlan10 master br0

cat > /etc/frr/frr.conf <<'FRR'
frr version 8.4.4
frr defaults traditional
hostname pyerima-3
service integrated-vtysh-config
log stdout
ip forwarding
!
router ospf
 ospf router-id 1.1.1.3
 network 10.0.13.0/30 area 0
 network 1.1.1.3/32 area 0
!
router bgp 65000
 bgp router-id 1.1.1.3
 no bgp default ipv4-unicast
 neighbor 1.1.1.1 remote-as 65000
 neighbor 1.1.1.1 update-source lo
 !
 address-family l2vpn evpn
  neighbor 1.1.1.1 activate
  advertise-all-vni
 exit-address-family
!
line vty
FRR

chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh restart
sleep 2
vtysh -c "show ip ospf neighbor"
vtysh -c "show bgp l2vpn evpn summary"
ip link show vxlan10
bridge link
