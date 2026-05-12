#!/bin/sh
# RR + spine
ip link set lo up
ip addr add 1.1.1.1/32 dev lo
ip addr add 10.0.12.1/30 dev eth0
ip addr add 10.0.13.1/30 dev eth1
ip addr add 10.0.14.1/30 dev eth2
ip link set eth0 up
ip link set eth1 up
ip link set eth2 up

cat > /etc/frr/frr.conf <<'FRR'
frr version 8.4.4
frr defaults traditional
hostname pyerima-1
service integrated-vtysh-config
log stdout
ip forwarding
!
router ospf
 ospf router-id 1.1.1.1
 network 10.0.12.0/30 area 0
 network 10.0.13.0/30 area 0
 network 10.0.14.0/30 area 0
 network 1.1.1.1/32 area 0
!
router bgp 65000
 bgp router-id 1.1.1.1
 no bgp default ipv4-unicast
 neighbor LEAFS peer-group
 neighbor LEAFS remote-as 65000
 neighbor LEAFS update-source lo
 neighbor LEAFS capability extended-nexthop
 neighbor 1.1.1.2 peer-group LEAFS
 neighbor 1.1.1.3 peer-group LEAFS
 neighbor 1.1.1.4 peer-group LEAFS
 !
 address-family l2vpn evpn
  neighbor LEAFS activate
  neighbor LEAFS route-reflector-client
 exit-address-family
!
line vty
FRR

chown frr:frr /etc/frr/frr.conf
/usr/lib/frr/frrinit.sh restart
sleep 2
vtysh -c "show ip ospf neighbor"
vtysh -c "show bgp l2vpn evpn summary"
