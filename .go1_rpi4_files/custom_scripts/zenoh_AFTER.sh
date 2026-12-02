#!/bin/bash

#starts helios container
sleep 90 ;
echo "Booting helios16p_kiss-icp_container on jetson xavier" ;
/usr/bin/ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml down' ;
( /usr/bin/ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml up -d' && \
echo "Helios16p_kiss-icp_container rebooted" ) || \
echo "ERROR: unable to start helios16p_kiss-icp_container on jetson xavier" #&& exit 2 ;

exit 0
