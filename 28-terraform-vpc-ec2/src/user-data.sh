#!/bin/bash
# A tiny web server using only what Amazon Linux 2023 already has,
# so the instance never needs to download anything.
mkdir -p /srv/www
echo "hello from lab 28, built by Terraform" > /srv/www/index.html
systemd-run --unit=lab28-web python3 -m http.server 80 --directory /srv/www
