# Config Files Reference

This directory contains template/reference configs for the homelab services.

## Structure
```
config/
├── systemd/
│   ├── 9router.service
│   ├── hermes-serve.service
│   └── hermes-adapter.service (TODO)
├── docker/
│   ├── hermes3d/
│   │   ├── docker-compose.yml
│   │   ├── Dockerfile.local
│   │   └── .env.example
│   ├── n8n/
│   │   └── docker-compose.yml (CasaOS managed)
│   └── photo-review/
│       └── docker-compose.prod.yml
├── nginx/
│   ├── web-raditya.conf
│   └── photo-review.conf
├── cron/
│   └── auto-shutdown
└── hermes/
    ├── config.yaml
    ├── .env (HERMES3D_OFFICE_TOKEN)
    └── hermes3d/settings.json
```
