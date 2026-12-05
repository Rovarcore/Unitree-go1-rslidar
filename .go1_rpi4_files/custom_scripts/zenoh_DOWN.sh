#!/bin/bash

# Stops both zenoh container on rpi4 and helios16p_kiss-icp container on jetson xavier

echo "Starting removal of zenoh container..."
/usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml down || echo "ERROR occurred while removing zenoh container"
/usr/bin/docker rm --force zenoh_go1_container || True
echo "Starting removal of helios16p_kiss-icp_container..."
ssh unitree@192.168.123.15 '/usr/local/bin/docker-compose -f /opt/docker_container_files/helios16p_kiss-icp_cyclone/docker-compose.yaml down' || echo "ERROR: unable to remove helios16p_kiss-icp_container on jetson xavier board"
ssh unitree@192.168.123.15 '/usr/bin/docker rm --force helios16p_kiss-icp_container' || True
echo "helios16p_kiss-icp_container removed"

exit 0

