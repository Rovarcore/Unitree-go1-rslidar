#!/bin/bash
#WLAN0
sudo  /sbin/ifconfig wlan0 up
#sudo  /usr/sbin/hostapd /etc/hostapd/hostapd.conf&
sudo /sbin/wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant_wlan0.conf -B
#WLAN2
#sudo  /sbin/ifconfig wlan2 up
#sudo  /usr/sbin/hostapd /etc/hostapd/hostapd.conf&
#sudo /sbin/wpa_supplicant -i wlan2 -c /etc/wpa_supplicant/wpa_supplicant_wlan2.conf -B
#WLAN1
sudo  /sbin/ifconfig wlan1 up
#sudo  /usr/sbin/hostapd /etc/hostapd/hostapd.conf&
sudo /sbin/wpa_supplicant -i wlan1 -c /etc/wpa_supplicant/wpa_supplicant_wlan1.conf -B

sudo /sbin/iptables -F
sudo /sbin/iptables -t nat -F

sudo /sbin/iptables -t nat -A POSTROUTING -o wlan1 -j MASQUERADE || true
sudo /sbin/iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE || true
sudo /sbin/iptables -A FORWARD -i wlan2 -o eth0  -j ACCEPT || true
sudo /sbin/iptables -A FORWARD -i eth0 -o wlan2 -j ACCEPT || true


sudo /sbin/iptables -t nat -A POSTROUTING -o wlan0 -j MASQUERADE || true
sudo /sbin/iptables -A FORWARD -i eth0 -o wlan0 -j ACCEPT || true
sudo /sbin/iptables -A FORWARD -i wlan0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true

sudo /sbin/iptables -t nat -A POSTROUTING -o wlan1 -j MASQUERADE || true
sudo /sbin/iptables -A FORWARD -i eth0 -o wlan1 -j ACCEPT || true
sudo /sbin/iptables -A FORWARD -i wlan1 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true

sudo iwconfig wlan0 power off

if [[ true ]]; then

#/opt/custom_scripts/firewall_and_router_via_config.sh &
sleep 30


current_wlan0_wifi=$( iwgetid wlan0 -r )
current_wlan1_wifi=$( iwgetid wlan1 -r )
current_wlan2_wifi=$( iwgetid wlan2 -r )

preferred_interface="wlan1"

if [[ true ]]; then

#for (( l=0 ; l<=1 ; l++ ));
#do
case "$current_"$preferred_interface"_wifi" in

"zeppelin-test" | "ROBOTICS_LAB" | "NETGEAR21-5G" )

sudo /opt/custom_scripts/zeppelin-test_conf.sh $preferred_interface &
;;

"LINKS-GUEST" )

sudo /opt/custom_scripts/LINKS-GUEST_conf.sh $preferred_interface &
;;

"LINKS-IOT" )

sudo /opt/custom_scripts/LINKS-IOT_conf.sh $preferred_interface &

;;

* )

:
;;

esac

#done
fi
fi
exit 0
