#!/bin/bash

# checks connection to internet, to jetson xavier board and then execute the UP script

c1=0
c2=0

#echo "Connection check to internet..." ;
#while [ $c1 != 1 ]
#do
#ping -c 3 8.8.8.8 && c1=1 ;
#done
#echo "Status CONNECTED to internet" ;
echo "Connection check to jetson xavier..." ;
while [ $c2 != 1 ]
do
ping -c 3 192.168.123.15 && c2=1 ;
done
#if [ $( docker ps | grep --max-count=1 "zenoh" ) -e '1' ] then
echo "Status CONNECTED to jetson xavier" ;
echo "Removing zenoh container on rpi4" ;
( /usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml down && echo "Zenoh container removed" ) || \
( echo "ERROR: unable to remove zenoh container" && true ) ;
/usr/bin/docker rm --force zenoh_go1_container || true ;
echo "Ready to start zenoh" ;
echo "Removing helios16p_kiss-icp_container on jetson xavier" ;
( /usr/bin/ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml down' && \
echo "helios16p_kiss-icp_container removed" ) || echo "ERROR: unable to remove helios16p_kiss-icp_container" ;
/usr/bin/ssh unitree@192.168.123.15 '/usr/bin/docker rm --force helios16p_kiss-icp_container' || true ;
echo "Ready to start helios16p_kiss-icp_container"

exit 0
