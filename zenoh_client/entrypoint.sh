#!/bin/ash

# Interfaccia per CycloneDDS (usata in cyclonedds_config.xml come ${ZENOH_IFACE}):
# quella della route di default, cosi' funziona su qualunque laptop.
# Per forzarla: ZENOH_IFACE=<nome> nell'environment del container.
if [ -z "$ZENOH_IFACE" ]; then
    ZENOH_IFACE=$(awk '$2 == "00000000" { print $1; exit }' /proc/net/route)
fi
if [ -z "$ZENOH_IFACE" ]; then
    echo "ERRORE: nessuna route di default, impossibile scegliere l'interfaccia. Imposta ZENOH_IFACE." >&2
    exit 1
fi
export ZENOH_IFACE
echo "CycloneDDS usa l'interfaccia: $ZENOH_IFACE"

#Current_Wifi=$( iwgetid -r )

#case "$Current_Wifi" in
#    "LINKS-GUEST")

#	./zenoh-bridge-ros2dds -c /zenoh_config_links_guest.json

#        ;;
#    "zeppelin-test" | "pattern3")
#
#	./zenoh-bridge-ros2dds -c /zenoh_config_zeppelin.json
	./zenoh-bridge-ros2dds -c /zenoh_config_demo.json

#        ;;
#    *)
#        ;;
#esac


