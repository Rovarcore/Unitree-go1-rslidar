#!/bin/bash

# starts zenoh container
# Il servizio e' oneshot: questo script gira una volta per boot, quindi il ritardo
# vale solo all'avvio. I riavvii in caso di crash li fa Docker (restart: on-failure).

sleep 30 ;

echo "Starting zenoh container" ;
exec /usr/bin/docker-compose -f /opt/docker_container_files/zenoh_go1/docker-compose.yaml up -d
