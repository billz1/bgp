# P3 - Discovering BGP with EVPN

This starter is aligned to the subject's P3 goals:
- use OSPF for the underlay
- use BGP EVPN with a route reflector design
- keep VXLAN VNI **10**
- use names containing `pyerima`
- include commented configuration files in `P3/configs`

The subject's diagram shows a small data center with 4 routers/VTEPs and hosts connected to selected leaves, using EVPN route reflection and OSPF for readability during evaluation. The final exported portable GNS3 project ZIP still needs to be created from GNS3 on your machine after import and testing. fileciteturn0file0

## Suggested node roles
- `_pyerima-1` = RR + spine
- `_pyerima-2` = leaf / VTEP with host 1
- `_pyerima-3` = leaf / VTEP with host 2
- `_pyerima-4` = leaf / VTEP with host 3
- `_pyerima-1_host` attached to `_pyerima-2`
- `_pyerima-2_host` attached to `_pyerima-3`
- `_pyerima-3_host` attached to `_pyerima-4`

## Interface plan used by the configs
### Routers
- `_pyerima-1`
  - `eth0` ↔ `_pyerima-2`
  - `eth1` ↔ `_pyerima-3`
  - `eth2` ↔ `_pyerima-4`
- `_pyerima-2`
  - `eth0` ↔ `_pyerima-1`
  - `eth1` ↔ `_pyerima-1_host`
- `_pyerima-3`
  - `eth0` ↔ `_pyerima-1`
  - `eth1` ↔ `_pyerima-2_host`
- `_pyerima-4`
  - `eth0` ↔ `_pyerima-1`
  - `eth1` ↔ `_pyerima-3_host`

### Hosts
- each host uses `eth0` toward its local leaf

## Underlay IP plan
- `_pyerima-1` `eth0` = `10.0.12.1/30`
- `_pyerima-2` `eth0` = `10.0.12.2/30`
- `_pyerima-1` `eth1` = `10.0.13.1/30`
- `_pyerima-3` `eth0` = `10.0.13.2/30`
- `_pyerima-1` `eth2` = `10.0.14.1/30`
- `_pyerima-4` `eth0` = `10.0.14.2/30`

## Loopbacks
- `_pyerima-1` lo = `1.1.1.1/32`
- `_pyerima-2` lo = `1.1.1.2/32`
- `_pyerima-3` lo = `1.1.1.3/32`
- `_pyerima-4` lo = `1.1.1.4/32`

These loopbacks are used as the VTEP source interfaces and EVPN/BGP router IDs.

## L2/VXLAN segment
- bridge: `br0`
- VNI: `10`
- VXLAN device: `vxlan10`
- host-side subnet for test traffic: `192.168.10.0/24`
  - `_pyerima-1_host` = `192.168.10.11/24`
  - `_pyerima-2_host` = `192.168.10.12/24`
  - `_pyerima-3_host` = `192.168.10.13/24`

For EVPN learning, bring one host at a time first if you want to reproduce the subject's progressive route type 2 learning. When no hosts are active, you should mainly see type 3 IMET routes for VNI 10. When hosts come up, the leaves should learn local MACs and advertise EVPN type 2 routes through the RR. fileciteturn0file0

## Files in this folder
- `configs/*.txt` = commented per-node notes you can keep in the repo
- `scripts/*.sh` = commands to paste into each router/host console
- `topology/topology.txt` = quick cabling reference

## Build / import prerequisites
You should already have the P1 images available in Docker and imported into GNS3:
- `badass-router:latest`
- `badass-host:latest`

Use those templates to create the P3 topology in GNS3.

## GNS3 setup steps
1. Open GNS3.
2. Create a new project named `P3`.
3. Drag in 4 router nodes from your `badass-router:latest` template.
4. Rename them:
   - `_pyerima-1`
   - `_pyerima-2`
   - `_pyerima-3`
   - `_pyerima-4`
5. Drag in 3 host nodes from your `badass-host:latest` template.
6. Rename them:
   - `_pyerima-1_host`
   - `_pyerima-2_host`
   - `_pyerima-3_host`
7. Cable them exactly as listed in `topology/topology.txt`.
8. Start all routers first.
9. Paste each router script into its console.
10. Start hosts and paste the host scripts.
11. Save the project.
12. Export the portable project from **File → Export portable project** and keep it inside `P3` for your repo, as the subject asks. fileciteturn0file0

## Router config order
Use this order:
1. `_pyerima-1` (RR)
2. `_pyerima-2`
3. `_pyerima-3`
4. `_pyerima-4`

After all routers are configured, verify OSPF first, then BGP EVPN, then VXLAN/bridge state, then hosts.

## Verification commands for evaluation
Run these on the routers.

### Check underlay / OSPF
```bash
ip addr
vtysh -c "show ip ospf neighbor"
vtysh -c "show ip route"
```

Expected:
- `_pyerima-1` has 3 OSPF neighbors
- each leaf has `_pyerima-1` as OSPF neighbor
- loopbacks `1.1.1.1` to `1.1.1.4` are reachable

### Check EVPN control plane
```bash
vtysh -c "show bgp l2vpn evpn summary"
vtysh -c "show bgp l2vpn evpn route type 3"
vtysh -c "show bgp l2vpn evpn"
```

Expected:
- RR session up to all three leaves
- all leaves have their EVPN session to RR established
- before hosts come up: mostly type 3 routes for VNI 10
- after hosts come up: type 2 MAC/IP routes should appear

### Check VXLAN / bridge on leaves
```bash
ip link show vxlan10
bridge link
bridge fdb show | grep vxlan10
bridge fdb show br br0
```

Expected:
- `vxlan10` exists and is attached to `br0`
- local host MACs appear on the leaf with the host
- remote MACs are learned after EVPN convergence and traffic

### Check end-to-end traffic
On hosts:
```bash
ip addr
ping -c 3 192.168.10.12
ping -c 3 192.168.10.13
```

On leaves while ping runs:
```bash
tcpdump -ni any icmp
```

## What to show during the eval
A clean way to present P3:
1. Show the topology and node names with `pyerima`.
2. Show `_pyerima-1` has 3 OSPF neighbors.
3. Show BGP EVPN summary on RR and one leaf.
4. Show type 3 routes first if you start with no hosts configured.
5. Bring up one host, then show type 2 route appears.
6. Bring up the remaining hosts.
7. Ping between hosts and show ICMP traversing the VXLAN/EVPN fabric.
8. Show `bridge fdb` / EVPN output on one leaf to explain MAC learning.

## Important notes
- These scripts are a starter for your local GNS3 lab and assume FRR is available in the router image from P1.
- You can paste the shell commands directly into the router consoles.
- The exact interface numbering in GNS3 must match the plan above.
- If your GNS3 template gives a different interface order, adjust the commands accordingly.
