#!/bin/bash

# Reboot zenoh and helios16p_kiss-icp containers

echo "Stopping zenoh container on rpi4" ;
/usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml down || echo "ERROR: unable to remove zenoh container" ;
echo "Stopping helios16p_kiss-icp_container on jetson xavier" ;
/usr/bin/ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml down' ;
echo "Starting zenoh container on rpi4" ;
/usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml up -d || echo "ERROR: unable to start zenoh container" ;
sleep 5 ;
echo "Starting helios16p_kiss-icp_container on jetson xavier" ;
/usr/bin/ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml up -d' || echo "ERROR: unable to start helios16p_kiss-icp_container on jetson xavier" && exit 2

exit 0
