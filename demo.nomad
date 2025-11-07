job "web" {
  datacenters = ["evulate-task-dc"]

  group "g" {
    count = 1

    network {
      port "http" { to = 80 }
    }

    task "nginx" {
      driver = "docker"
      config {
        image = "nginx:alpine"
      }

      service {
        name = "web"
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
