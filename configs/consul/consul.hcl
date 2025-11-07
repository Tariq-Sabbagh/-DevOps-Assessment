server           = true
bootstrap_expect = 1
datacenter       = "dc1"
data_dir         = "/var/lib/consul"

bind_addr   = "0.0.0.0"
client_addr = "0.0.0.0"
advertise_addr = "127.0.0.1"


ui_config { enabled = true }

acl {
  enabled                  = true
  default_policy           = "deny"
  down_policy              = "extend-cache"
  enable_token_persistence = true
}

