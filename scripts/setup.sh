#!/usr/bin/env bash
set -euo pipefail

require_cmd() { command -v "$1" >/dev/null 2>&1 || { echo "Missing $1"; exit 1; }; }
for c in consul vault nomad jq curl; do require_cmd "$c"; done

# ENV vars 
: "${CONSUL_HTTP_ADDR:=http://127.0.0.1:8500}"   
: "${CONSUL_HTTP_TOKEN:=$CONSUL_APP_TOKEN}"                       
export CONSUL_HTTP_ADDR

# paths
USER_NAME="$(id -un)"
ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CONF_DIR="$ROOT_DIR/configs"
NOMAD_DATA="$HOME/nomad-data"
mkdir -p "$NOMAD_DATA/alloc"

# =====[ 1) Consul ]=====
sudo mkdir -p /etc/consul.d /var/lib/consul
sudo cp "$CONF_DIR/consul/consul.hcl" /etc/consul.d/consul.hcl
sudo chown -R consul:consul /etc/consul.d /var/lib/consul
sudo systemctl enable --now consul || true

for i in {1..20}; do
  if curl -fsS "$CONSUL_HTTP_ADDR/v1/status/leader" >/dev/null; then break; fi
  sleep 0.5
done
curl -fsS "$CONSUL_HTTP_ADDR/v1/status/leader" || { echo "Consul not ready"; exit 1; }

export CONSUL_HTTP_TOKEN

# =====[ 2) Vault ]=====
sudo mkdir -p /etc/vault.d /opt/vault/data
sudo cp "$CONF_DIR/vault/vault.hcl" /etc/vault.d/vault.hcl
sudo chown -R vault:vault /etc/vault.d /opt/vault
sudo systemctl enable --now vault || true

export VAULT_ADDR=http://127.0.0.1:8200



# =====[ 3) Vault ⇄ Consul (Secrets Engine) ]=====
if ! vault secrets list | grep -q "^consul/"; then
  vault secrets enable consul
fi
vault write consul/config/access address="$CONSUL_HTTP_ADDR" token="$CONSUL_HTTP_TOKEN"

# =====[ 4) Consul role]=====
consul acl policy upsert -name service-read -rules @"$CONF_DIR/consul/policies/service-read.hcl"
consul acl policy upsert -name nomad-write   -rules @"$CONF_DIR/consul/policies/nomad-write.hcl"

# =====[ 5) Vault role ]=====
vault write consul/roles/service-read policies="service-read" ttl="1h"

# =====[ 6) Issue the Nomad token from Consul and type nomad.hcl]=====
NOMAD_CONSUL_TOKEN="$(consul acl token create -description 'nomad client token' -policy-name nomad-write -format json | jq -r .SecretID)"

sudo mkdir -p /etc/nomad.d
sed "s#<YOUR_USER>#$USER_NAME#g; s#<NOMAD_CONSUL_TOKEN>#$NOMAD_CONSUL_TOKEN#g" \
  "$CONF_DIR/nomad/nomad.hcl" | sudo tee /etc/nomad.d/nomad.hcl >/dev/null

sudo chown -R nomad:nomad /etc/nomad.d "$NOMAD_DATA"
sudo chmod 640 /etc/nomad.d/nomad.hcl
sudo systemctl enable --now nomad || true
sleep 2


nomad node status -self -verbose | grep -i 'consul.version\|consul.address' || true

echo "Setup step finished."


