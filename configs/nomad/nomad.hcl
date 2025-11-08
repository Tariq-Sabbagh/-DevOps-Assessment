data_dir  = "/home/$USER/nomad-data"
bind_addr = "0.0.0.0"

server {
  enabled          = true
  bootstrap_expect = 1
}

client {
  enabled = true
  servers = ["127.0.0.1"]
  alloc_dir = "/home/$USER/nomad-data/alloc"
}

consul {
  address = "127.0.0.1:8500"
  token   = "$NOMAD_CONSUL_TOKEN"
}

vault {
  address = "http://127.0.0.1:8200"
  token   = "hvs.CAESIHwkmvI5cMyQYDscv8I2rSjSO_Lpf3zF4640WclhKgF0Gh4KHGh2cy43dzVhZFRnTjNWUjh2QmFtbnFlMGZJaDU"
}

