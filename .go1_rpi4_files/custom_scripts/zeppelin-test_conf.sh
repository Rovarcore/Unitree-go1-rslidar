#!/bin/bash

# Sets masquerade on wlan0 and policy between eth0 and wlan0 interfaces
sudo /sbin/iptables -t nat -A POSTROUTING -o $1 -j MASQUERADE || true
sudo /sbin/iptables -A FORWARD -i eth0 -o $1 -j ACCEPT || true
sudo /sbin/iptables -A FORWARD -i $1 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true

# Sets ip addresses that will be used by go1 boards
sudo /sbin/ip addr add 192.168.50.133/24 dev $1 || true
sudo /sbin/ip addr add 192.168.50.143/24 dev $1 || true
sudo /sbin/ip addr add 192.168.50.146/24 dev $1 || true
sudo /sbin/ip addr add 192.168.50.147/24 dev $1 || true
sudo /sbin/ip addr add 192.168.50.148/24 dev $1 || true

# Ip routing throught local router
sudo /sbin/ip route add default via 192.168.50.1 dev $1 || true

# Prerouting
sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.133 -j DNAT --to-destination 192.168.123.161 || true #to Rpi
sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.143 -j DNAT --to-destination 192.168.123.10 || true #to MCU
sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.146 -j DNAT --to-destination 192.168.123.13 || true #to jetson nano ... .13
sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.147 -j DNAT --to-destination 192.168.123.14 || true #to jetson nano ... .14
sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.148 -j DNAT --to-destination 192.168.123.15 || true #to jetson nano xavier ... .15
# Postrouting
sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.161 -o $1 -j SNAT --to-source 192.168.50.133 || true
sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.10 -o $1 -j SNAT --to-source 192.168.50.143 || true
sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.13 -o $1 -j SNAT --to-source 192.168.50.146 || true
sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.14 -o $1 -j SNAT --to-source 192.168.50.147 || true
sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.15 -o $1 -j SNAT --to-source 192.168.50.148 || true

exit 0










