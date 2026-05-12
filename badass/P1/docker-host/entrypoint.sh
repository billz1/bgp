#!/bin/sh
set -e

# Keep image generic: no default IP configuration.
# Do not force hostname changes here because unprivileged Docker runs
# often reject sethostname(). GNS3 template names will identify the node.

exec /bin/sh
