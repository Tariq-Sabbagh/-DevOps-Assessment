# Consul
curl -s 127.0.0.1:8500/v1/status/leader
consul members

# Vault
export VAULT_ADDR=http://127.0.0.1:8200
vault status

# Vault -> Consul
CONSUL_APP_TOKEN=$(vault read -format=json consul/creds/service-read | jq -r .data.token)
curl -s -H "X-Consul-Token: $CONSUL_APP_TOKEN" 127.0.0.1:8500/v1/catalog/services | jq .

# Nomad
nomad server members
nomad node status
nomad job status web
