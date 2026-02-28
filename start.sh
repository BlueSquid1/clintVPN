set -e

./autotune build ./docker-compose.yml
VPS_IP=$(./autotune status ./docker-compose.yml)

PEER1=$(./autotune logs ./docker-compose.yml docker exec wireguard cat /config/peer1/peer1.conf)
WITH_VPS_IP=$(echo "${PEER1}" | sed "s/{{REMOTE_IP}}/${VPS_IP}/g" | sed "s/DNS = 1.1.1.1//g")
WITH_ROUTE_FOR_DOCKER_TRAFFIC=$(echo "${WITH_VPS_IP}" | sed "/^ListenPort/a PostUp = ip rule add to 192.168.65.0/24 lookup main priority 100\nPostDown = ip rule delete to 192.168.65.0/24 lookup main priority 100")
echo "${WITH_ROUTE_FOR_DOCKER_TRAFFIC}" > /etc/wireguard/wg0.conf

wg-quick up wg0
nft -f ./nftables.conf
