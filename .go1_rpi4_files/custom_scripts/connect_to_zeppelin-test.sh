#!/bin/bash



sudo ifconfig wlan0 down
sudo pkill wpa_supplicant
sleep 5
sudo ifconfig wlan0 up
sudo hostapd /etc/hostapd/hostapd.conf&
sudo wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant_zeppelin-test.conf -B

exit 0
