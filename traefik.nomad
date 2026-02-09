job "traefik" {
  datacenters = ["homelab"]
  type        = "service"

  group "traefik" {
    count = 1

    network {
      mode = "host"
      port "web" {
        static = 80
      }
      port "websecure" {
        static = 443
      }
      port "ui" {
        static = 8080
      }
    }

    task "traefik" {
      driver = "docker"

      config {
        image = "traefik@sha256:7a4ed730cae1fd3aea7db703c77c5f27cc5550748e492cd963a386f409562568"
        network_mode = "host"
        privileged = true
        volumes = [
          "/var/run/docker.sock:/var/run/docker.sock:ro",
          "/opt/homelab/services/traefik/config:/etc/traefik:rw",
          "/opt/homelab/services/traefik/logs:/var/log/traefik:rw"
        ]
        args = ["--configFile=/etc/traefik/traefik-working.yml"]
      }

      template {
        data = <<-EOF
{{ with nomadVar "nomad/jobs/traefik" }}
CLOUDFLARE_EMAIL={{ .CLOUDFLARE_EMAIL }}
CLOUDFLARE_DNS_API_TOKEN={{ .CLOUDFLARE_DNS_API_TOKEN }}
{{ end }}
EOF
        destination = "secrets/cloudflare.env"
        env         = true
      }

      service {
        name = "traefik-dashboard"
        port = "ui"
        tags = [
          "traefik.enable=true",
          "traefik.http.routers.dashboard.rule=Host(`traefik.lab.sellingtron.com`)",
          "traefik.http.routers.dashboard.service=api@internal",
          "traefik.http.routers.dashboard.tls=true",
          "traefik.http.routers.dashboard.tls.certresolver=letsencrypt",
        ]
      }

      resources {
        cpu    = 500
        memory = 512
      }
    }
  }
}
