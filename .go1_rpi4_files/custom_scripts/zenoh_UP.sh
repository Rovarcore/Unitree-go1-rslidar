#!/bin/bash

# starts zenoh container
# oneshot service: once at boot
# only at start. restarts are managed by docker (restart: on-failure).

sleep 30 ;

echo "Starting zenoh container" ;
exec /usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml up -d
