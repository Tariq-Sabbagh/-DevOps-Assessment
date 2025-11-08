job "web-secrets" {
  datacenters = ["dc1"]
  type        = "service"

  group "g" {
    count = 1

    network {
      port "http" { to = 80 }
    }

    task "nginx" {
      driver = "docker"

      env {
        VAULT_ADDR  = "http://127.0.0.1:8200"
        VAULT_TOKEN = "${APP_READ_TOKEN}"
      }

      config {
        image      = "alpine:3.20"
        ports      = ["http"]
        entrypoint = ["/bin/sh","-c"]
        args       = ["/local/init.sh"]
      }

      template {
        destination = "local/init.sh"
        perms       = "0755"
        data = <<'EOH'
#!/bin/sh
set -eu
apk add --no-cache nginx jq curl >/dev/null

JSON="$(curl -s -H "X-Vault-Token: ${VAULT_TOKEN}" "${VAULT_ADDR}/v1/kv/data/app")"
API="$(echo "$JSON" | jq -r '.data.data.API_KEY')"
DBP="$(echo "$JSON" | jq -r '.data.data.DB_PASSWORD')"

mkdir -p /local/secrets /etc/nginx/html
printf "API_KEY=%s\nDB_PASSWORD=%s\n" "$API" "$DBP" > /local/secrets/app.env
printf "<h1>OK</h1><p>API_KEY=%s</p>\n" "$API" > /etc/nginx/html/index.html

nginx -g "daemon off;"
EOH
      }

      service {
        name = "web-secrets"
        port = "http"
        check {
          type     = "http"
          path     = "/"
          interval = "5s"
          timeout  = "2s"
        }
      }
    }
  }
}