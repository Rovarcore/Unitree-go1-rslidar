#!/bin/bash
#sudo iptables -t nat -A POSTROUTING -o wlan1 -j MASQUERADE || true
#sudo iptables -t nat -A POSTROUTING -o eth0 -j MASQUERADE || true

#sudo iptables -A FORWARD -i wlan1 -o eth0  -j ACCEPT || true
#sudo iptables -A FORWARD -i eth0 -o wlan1 -j ACCEPT || true

#mask to wlan0, needed to let jetson nano dialogue with wifi

#sudo ifconfig wlan1 down
#sudo ifconfig wlan0 down
#sudo pkill wpa_supplicant

#sleep 5
#sudo ifconfig wlan1 up
#sudo ifconfig wlan0 up
#sudo hostapd /etc/hostapd/hostapd.conf&

#sudo wpa_supplicant -i wlan0 -c /etc/wpa_supplicant/wpa_supplicant_LINKS-GUEST.conf -B


sudo /sbin/iptables -t nat -A POSTROUTING -o wlan0 -j MASQUERADE || true
sudo /sbin/iptables -A FORWARD -i eth0 -o wlan0 -j ACCEPT || true
sudo /sbin/iptables -A FORWARD -i wlan0 -o eth0 -m state --state RELATED,ESTABLISHED -j ACCEPT || true

#set ip addresses that will be used by go1 boards
sleep 10

Current_Wifi=$( iwgetid -r )

case "$Current_Wifi" in
    "LINKS-GUEST")
	# Add ip addresses
	sudo /sbin/ip addr add 172.30.231.133/24 dev wlan0 || true
	sudo /sbin/ip addr add 172.30.231.143/24 dev wlan0 || true
	sudo /sbin/ip addr add 172.30.231.146/24 dev wlan0 || true
	sudo /sbin/ip addr add 172.30.231.147/24 dev wlan0 || true
	sudo /sbin/ip addr add 172.30.231.148/24 dev wlan0 || true
	# Ip routing throught local router
	sudo /sbin/ip route add default via 172.30.231.1 dev wlan0 || true
        # Prerouting
	sudo /sbin/iptables -t nat -A PREROUTING -d 172.30.231.133 -j DNAT --to-destination 192.168.123.161 || true #to Rpi
	sudo /sbin/iptables -t nat -A PREROUTING -d 172.30.231.143 -j DNAT --to-destination 192.168.123.10 || true #to MCU
	sudo /sbin/iptables -t nat -A PREROUTING -d 172.30.231.146 -j DNAT --to-destination 192.168.123.13 || true #to jetson nano ... .13
	sudo /sbin/iptables -t nat -A PREROUTING -d 172.30.231.147 -j DNAT --to-destination 192.168.123.14 || true #to jetson nano ... .14
	sudo /sbin/iptables -t nat -A PREROUTING -d 172.30.231.148 -j DNAT --to-destination 192.168.123.15 || true #to jetson nano xavier ... .15
	# Postrouting
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.161 -o wlan0 -j SNAT --to-source 172.30.231.133 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.10 -o wlan0 -j SNAT --to-source 172.30.231.143 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.13 -o wlan0 -j SNAT --to-source 172.30.231.146 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.14 -o wlan0 -j SNAT --to-source 172.30.231.147 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.15 -o wlan0 -j SNAT --to-source 172.30.231.148 || true

	sudo /opt/custom_scripts/login_LINKS-GUEST.sh &
        ;;
    "zeppelin-test" || "ROBOTICS_LAB")
        # Add ip addresses
	sudo /sbin/ip addr add 192.168.50.134/24 dev wlan0 || true #134 is an exception to the rule
	sudo /sbin/ip addr add 192.168.50.143/24 dev wlan0 || true
	sudo /sbin/ip addr add 192.168.50.146/24 dev wlan0 || true
	sudo /sbin/ip addr add 192.168.50.147/24 dev wlan0 || true
	sudo /sbin/ip addr add 192.168.50.148/24 dev wlan0 || true
	# Ip routing throught local router
	sudo /sbin/ip route add default via 192.168.50.1 dev wlan0 || true
	# Prerouting
	sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.133 -j DNAT --to-destination 192.168.123.161 || true #to Rpi
	sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.143 -j DNAT --to-destination 192.168.123.10 || true #to MCU
	sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.146 -j DNAT --to-destination 192.168.123.13 || true #to jetson nano ... .13
	sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.147 -j DNAT --to-destination 192.168.123.14 || true #to jetson nano ... .14
	sudo /sbin/iptables -t nat -A PREROUTING -d 192.168.50.148 -j DNAT --to-destination 192.168.123.15 || true #to jetson nano xavier ... .15
	# Postrouting
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.161 -o wlan0 -j SNAT --to-source 192.168.50.133 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.10 -o wlan0 -j SNAT --to-source 192.168.50.143 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.13 -o wlan0 -j SNAT --to-source 192.168.50.146 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.14 -o wlan0 -j SNAT --to-source 192.168.50.147 || true
	sudo /sbin/iptables -t nat -A POSTROUTING -s 192.168.123.15 -o wlan0 -j SNAT --to-source 192.168.50.148 || true

        ;;
    *)
:
        ;;
esac

#ip route mapping
#sudo ip route replace default via 192.168.123.1 dev eth0 src 192.168.123.161 metric 200
#sudo ip route replace default via 192.168.12.1 dev wlan1 src 192.168.12.1 metric 300

#sudo ip route replace default via 192.168.50.1 dev wlan0 src 192.168.50.133 metric 100
#sudo ip route replace default via 192.168.123.1 dev eth0 src 192.168.123.161 metric 202
#sudo ip route replace default via 192.168.12.1 dev wlan1 src 192.168.12.1 metric 305
#sudo ip route replace 172.17.0.0/16 dev docker0 proto kernel scope link src 172.17.0.1 linkdown
#sudo ip route replace 192.168.12.0/24 dev wlan1 proto dhcp scope link src 192.168.12.1 metric 305
#sudo ip route replace 192.168.50.0/24 dev wlan0 proto dhcp scope link src 192.168.50.133 metric 303
#sudo ip route replace 192.168.123.0/24 dev eth0 proto dhcp scope link src 192.168.123.161 metric 202
#sudo ip route replace 224.0.0.0/4 dev lo scope link

#preroutes packages coming from wlan ips to corresponding go1 internal board

# END custom add by Gabriele Barletta

exit 0












# end
