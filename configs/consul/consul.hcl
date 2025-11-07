server           = true
bootstrap_expect = 1
datacenter       = "evulate-task-dc"
data_dir         = "/var/lib/consul"

bind_addr   = "0.0.0.0"
client_addr = "0.0.0.0"


ui_config { enabled = true }

acl {
  enabled                  = true
  default_policy           = "deny"
  down_policy              = "extend-cache"
  enable_token_persistence = true
}

