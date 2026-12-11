#!/bin/bash
# A lancer sur une instance démarrée depuis l'AMI v1.0.0 (Nginx + site)
set -e

apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y netdata

# Par défaut Netdata n'écoute qu'en local : on l'ouvre sur le réseau
sed -i 's/bind socket to IP = 127.0.0.1/bind socket to IP = 0.0.0.0/' /etc/netdata/netdata.conf
systemctl enable netdata
systemctl restart netdata
