#!/bin/bash

#kill wpa_supplicant and set interfaces down

sudo /sbin/ifconfig wlan0 down
sudo /usr/bin/pkill wpa_supplicant

sleep 5
sudo  /sbin/ifconfig wlan0 up
#sudo  /usr/sbin/hostapd /etc/hostapd/hostapd.conf &

sudo  /sbin/wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant.conf   #reconfigure

sudo /sbin/iptables -F
sudo /sbin/iptables -t nat -F
sudo /sbin/iptables -t nat -A POSTROUTING -o wlan1 -j MASQUERADE
sudo /sbin/iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE

sudo /sbin/iptables -A FORWARD -i wlan1 -o eth0  -j ACCEPT
sudo /sbin/iptables -A FORWARD -i eth0 -o wlan1 -j ACCEPT

#mask to wlan0, needed to let jetson nano dialogue with wifi
#sudo /sbin/iptables -t nat -A POSTROUTING -o wlan0 -j MASQUERADE || true
#sudo /sbin/iptables -A FORWARD -i eth0 -o wlan0 -j ACCEPT || true
#sudo /sbin/iptables -A FORWARD -i wlan0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true
#sleep 15
#sudo /opt/custom_scripts/firewall_and_router_via_config.sh &

exit 0

