# P2 - Discovering a VXLAN

This starter is aligned to the subject requirements for **Part 2**:
- use **VXLAN ID 10**
- use a bridge named **br0**
- demonstrate the setup first in **static mode** and then in **dynamic multicast mode**
- keep equipment names consistent and include the login `pyerima`

The subject says P2 must be rendered in a `P2` folder with commented config files, and exported later as a **portable GNS3 ZIP** from your machine. It also explicitly requires **VXLAN ID 10** and **br0**. fileciteturn0file0

## What is inside

- `scripts/static/` : exact commands for the static VXLAN version
- `scripts/group/`  : exact commands for the multicast VXLAN version
- `configs/`        : commented notes for each equipment

## Required images from P1

Use the same two Docker templates you created in P1:
- `badass-router:latest`
- `badass-host:latest`

## GNS3 topology

Create this topology in GNS3:

```text
_pyerima-1_s or _pyerima-1_g ---- _pyerima-2_s or _pyerima-2_g
        |                                 |
   _pyerima-1_host                   _pyerima-2_host
```

### Interface plan

For both the static and multicast labs:
- `eth0` on each router = underlay link between the two routers
- `eth1` on each router = local host-facing interface
- the host containers each use `eth0`

### IP plan

Underlay:
- Router 1 `eth0` = `192.168.12.1/24`
- Router 2 `eth0` = `192.168.12.2/24`

Overlay host IPs:
- Host 1 `eth0` = `10.0.0.1/24`
- Host 2 `eth0` = `10.0.0.2/24`

## GNS3 templates

### Router templates
Create **two router templates** from `badass-router:latest`:
- `_pyerima-1_s` and `_pyerima-2_s` for the static lab
- `_pyerima-1_g` and `_pyerima-2_g` for the multicast lab

Give each router **2 adapters**.
Enable privileged/container capabilities if your GNS3 setup offers that option.

### Host templates
Create host templates from `badass-host:latest`:
- `_pyerima-1_host`
- `_pyerima-2_host`

Give each host **1 adapter**.

## Static VXLAN lab

Start the two routers and the two hosts.
Open a console on each node and run the matching script contents manually, or paste the commands line by line.

### Router 1 static
Use `scripts/static/_pyerima-1_s.sh`

### Router 2 static
Use `scripts/static/_pyerima-2_s.sh`

### Host 1
Use `scripts/static/_pyerima-1_host.sh`

### Host 2
Use `scripts/static/_pyerima-2_host.sh`

## Multicast VXLAN lab

Replace the two static routers with the two multicast routers in a separate GNS3 project, or stop the lab and clear/restart the nodes.

### Router 1 multicast
Use `scripts/group/_pyerima-1_g.sh`

### Router 2 multicast
Use `scripts/group/_pyerima-2_g.sh`

### Host 1
Use `scripts/group/_pyerima-1_host.sh`

### Host 2
Use `scripts/group/_pyerima-2_host.sh`

## What to verify

### 1) VXLAN interface details
On each router:

```bash
ip -d link show vxlan10
```

You should see:
- `vxlan id 10`
- the static `remote` address in static mode, or `group 239.1.1.1` in multicast mode
- device bound to `eth0`

### 2) Bridge exists and contains the host-facing and VXLAN ports
On each router:

```bash
bridge link
ip link show br0
```

You should see `br0` up, and both `eth1` and `vxlan10` enslaved to the bridge.

### 3) End-to-end host ping
On Host 1:

```bash
ping -c 4 10.0.0.2
```

On Host 2:

```bash
ping -c 4 10.0.0.1
```

### 4) MAC learning / forwarding database
On each router:

```bash
bridge fdb show
```

The subject shows checking the MAC address table, so this is one of the key commands to demonstrate. fileciteturn0file0

### 5) Observe VXLAN traffic on the underlay
On either router:

```bash
tcpdump -ni eth0 udp port 4789
```

Then trigger traffic by pinging between the hosts.
You should see encapsulated VXLAN traffic on the router underlay link.

## What to show during evaluation

Show these in order:

1. **Topology in GNS3**
   - two routers
   - two hosts
   - host connected locally to each router
   - router-to-router underlay link

2. **The required bridge and VNI**
   - `ip -d link show vxlan10`
   - `ip link show br0`

3. **Static mode works**
   - host-to-host ping succeeds
   - `bridge fdb show`
   - `tcpdump -ni eth0 udp port 4789`

4. **Multicast mode works**
   - `ip -d link show vxlan10` shows multicast group
   - host-to-host ping succeeds
   - `bridge fdb show`

5. **Explain the difference**
   - static mode uses a fixed remote VTEP
   - multicast mode uses a multicast group for dynamic flood/learn behavior

## Common problems and fixes

### `RTNETLINK answers: Operation not permitted`
Your node is missing enough privileges in Docker/GNS3.
Use privileged mode or add NET_ADMIN capability in the template.

### Host cannot ping across the VXLAN
Check:
- `eth0` underlay IPs on both routers
- `vxlan10` exists on both routers
- `eth1` and `vxlan10` are attached to `br0`
- host IPs are in the same subnet (`10.0.0.0/24`)
- `tcpdump -ni eth0 udp port 4789` shows encapsulated traffic

### `bridge` command missing
Your router image should already include `iproute2`. If needed, verify it inside the router image.

## Final submission reminder

After you have the project working in GNS3:
- save the project in `P2`
- export it from **File -> Export portable project**
- keep the export ZIP visible in your repository

The PDF shows that the work must be inside the root folders `P1`, `P2`, and `P3`, with the GNS3 project export visible in the repository. fileciteturn0file0
