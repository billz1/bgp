# P1 - GNS3 configuration with Docker

This folder is a starter for the **mandatory P1** part of the BADASS subject.
The subject requires two Docker images to be created and used in GNS3:
- one simple host image with busybox or equivalent
- one routing image with packet routing software and active/configured **BGPD**, **OSPFD**, and an **IS-IS** service
- no default IP address configured in the images
- equipment names that include a group member login (`pyerima` here)

## Included files
- `docker-host/`: Alpine-based host image
- `docker-router/`: Debian + FRR image with zebra, bgpd, ospfd, isisd, staticd
- `configs/`: small comment files you can keep in the repo for the defense

## Important note about names
The subject examples use names like `_wil-2` in GNS3. That is fine for the **GNS3 node name**.
However, FRR itself rejects hostnames that start with `_`, so the internal FRR hostname in the router config is `pyerima-2`.
This avoids the FRR error `Please specify string starting with alphabet or number`.

## 1. Build the images
From inside `P1`:

```bash
cd P1
docker build -t badass-host:latest ./docker-host
docker build -t badass-router:latest ./docker-router
docker images | grep badass
```

Expected result: you should see both `badass-host` and `badass-router` in `docker images`.

## 2. Quick Docker-only test
### Host image
```bash
docker run --rm -it --name test-host badass-host:latest
```
Inside the container:
```bash
ip a
which ping
which tcpdump
exit
```
You should get a shell and the tools should exist.

### Router image
```bash
docker run --rm -it --privileged --name test-router badass-router:latest
```
Inside the container:
```bash
ps aux | grep frr
vtysh -c "show running-config"
vtysh -c "show ip ospf"
vtysh -c "show bgp summary"
```
Expected result:
- FRR daemons are running
- `vtysh` works
- BGP and OSPF commands return output without config parse errors

## 3. End-to-end ping test with Docker only
Create a test network:

```bash
docker network rm badass-net 2>/dev/null || true
docker network create badass-net
```

Start the router in terminal 1:

```bash
docker run --rm -it   --privileged   --name test-router   --network badass-net   badass-router:latest
```

Inside the router:

```bash
ip link set eth0 up
ip addr add 10.10.10.1/24 dev eth0
ip addr show eth0
```

Start the host in terminal 2:

```bash
docker run --rm -it   --name test-host   --network badass-net   --cap-add NET_ADMIN   badass-host:latest
```

Inside the host:

```bash
ip link set eth0 up
ip addr add 10.10.10.2/24 dev eth0
ip addr show eth0
ping -c 3 10.10.10.1
```

Back on the router:

```bash
ping -c 3 10.10.10.2
```

Expected result: both pings succeed.

## 4. Import into GNS3
Open GNS3 and create two Docker templates.

### Template A: host
- **Image**: `badass-host:latest`
- **Template name**: `_pyerima-1_host`
- **Adapters**: 1
- **Console**: `/bin/sh`

### Template B: router
- **Image**: `badass-router:latest`
- **Template name**: `_pyerima-2`
- **Adapters**: 2 or more
- **Console**: `/bin/sh`
- If your GNS3 version has a privilege/capability option for Docker nodes, enable it.

If GNS3 asks for a startup command, use:

```bash
/entrypoint.sh
```

## 5. Build the P1 topology in GNS3
Create a very small topology:
- one `_pyerima-1_host`
- one `_pyerima-2`
- one link between them

Start both nodes, then open both consoles.

### On the router console
```bash
vtysh -c "show running-config"
ip link
```

### On the host console
```bash
ip link
```

Now assign **temporary runtime IPs** for the demonstration.

### Router
```bash
ip link set eth0 up
ip addr add 10.10.10.1/24 dev eth0
ping -c 3 10.10.10.2
```

### Host
```bash
ip link set eth0 up
ip addr add 10.10.10.2/24 dev eth0
ping -c 3 10.10.10.1
```

Expected result: both pings succeed.

## 6. What to show during the evaluation
The goal of P1 is not advanced routing yet. It is to show that both Docker images exist, run in GNS3, and that the routing image contains the required services.

Show the evaluator these points in this order:

### A. Show repository structure
At the root of your repo:
```bash
find P1 -maxdepth 3 -type f | sort
```
Explain that P1 contains:
- the Dockerfiles
- the FRR configs
- the comment/config files
- the exported portable project zip after you create it in GNS3

### B. Show that both images build
```bash
cd P1
docker images | grep badass
```

### C. Show the two nodes in GNS3
Open the P1 topology and point out:
- `_pyerima-1_host`
- `_pyerima-2`

Mention that the node names include your login as required by the subject.

### D. Show the router services
On `_pyerima-2`:
```bash
ps aux | grep frr
vtysh -c "show running-config"
vtysh -c "show ip ospf"
vtysh -c "show bgp summary"
```
Explain that the image contains and starts:
- zebra
- bgpd
- ospfd
- isisd

### E. Show there is no default project IP baked into the image
Before you manually assign addresses, run:
```bash
ip addr show
```
Explain that the image itself does not preconfigure the project interfaces, which matches the subject requirement.

### F. Show basic connectivity after runtime configuration
Assign temporary IPs on the link and show a successful ping.
This proves both nodes work in GNS3 and can communicate.

## 7. Portable project export for submission
The subject requires a portable GNS3 export zip to be visible in the repository.
After your P1 topology works in GNS3:

1. Open the project in GNS3
2. Go to **File**
3. Click **Export portable project**
4. Save the zip inside `P1/`

Suggested name:
```text
P1.gns3project
```
(or whatever your GNS3 export dialog produces, as long as the zip is kept in `P1` and visible in the repo)

## 8. Common issues and fixes
### `hostname: sethostname: Operation not permitted`
That usually happens in plain Docker runs when the container is not privileged.
It is harmless for this starter because the host image no longer forces a hostname change.

### `Please specify string starting with alphabet or number`
That comes from FRR when the FRR hostname starts with `_`.
This starter already fixes it by using `pyerima-2` inside FRR.
The **GNS3 node name** can still be `_pyerima-2`.

### `RTNETLINK answers: Operation not permitted`
For Docker-only interface changes, start the host with:
```bash
--cap-add NET_ADMIN
```
or use `--privileged` for testing.

## 9. Subject alignment summary
This P1 starter is aligned with the uploaded subject because it provides:
- two Docker images
- a host image with busybox-equivalent tools
- a routing image with packet routing software and active/configured BGPD, OSPFD, and IS-IS service
- no default project IP address in the images
- names using the login `pyerima`

You still need to create the final **portable GNS3 export zip** on your own machine after importing the templates and saving the project.
