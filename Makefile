.PHONY: deploy stop status

deploy:
	nomad job run traefik.nomad

stop:
	nomad job stop -purge $(basename traefik.nomad .nomad)

status:
	nomad job status $(basename traefik.nomad .nomad)
