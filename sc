#!/usr/bin/env bash

echo "##############################"
echo "     SOCAT HELPER SCRIPT      "
echo "##############################"
echo
echo

read -rp "local protocol (tcp4/6 or udp4/6): " LOC_PROT
read -rp "local port: " LPORT
read -rp "dest protocol (tcp4/6 or udp4/6): " DEST_PROT
read -rp "dest IP: " DESTIP
read -rp "dest port: " DPORT

socat -dd "$LOC_PROT"-listen:"$LPORT",fork,reuseaddr "$DEST_PROT":"$DESTIP":"$DPORT"


