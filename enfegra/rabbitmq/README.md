# RabbitMQ

Production-ready RabbitMQ message broker container image. Includes the management UI and Prometheus metrics plugins enabled by default.

## Build

```bash
docker build -t enfegra/rabbitmq:4.4.1 .
```

## Image

- **Image:** `enfegra/rabbitmq:4.4.1`
- **Registry:** docker.io
- **Base:** rabbitmq:4.4.1

## Ports

| Port | Protocol | Description |
|------|----------|-------------|
| 5672 | AMQP | AMQP protocol |
| 5671 | AMQP + TLS | AMQP over TLS |
| 15672 | HTTP | Management UI / HTTP API |
| 15671 | HTTPS | Management UI over TLS |
| 4369 | EPMD | Erlang peer discovery |
| 25672 | BEAM | Inter-node communication |
| 5551 | Stream | Stream protocol |
| 5552 | Stream + TLS | Stream protocol over TLS |

## Volumes

Persistent data is stored in `/data/rabbitmq/`:

```bash
docker run -d -v rabbitmq-data:/data/rabbitmq enfegra/rabbitmq:4.4.1
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `RABBITMQ_DEFAULT_USER` | `guest` | Default username |
| `RABBITMQ_DEFAULT_PASS` | `guest` | Default password |
| `RABBITMQ_DEFAULT_VHOST` | `/` | Default virtual host |
| `RABBITMQ_NODE_TYPE` | `stats` | Node type (stats or disc) |
| `RABBITMQ_NODE_NAME` | `rabbit@localhost` | Erlang node name |
| `RABBITMQ_DATA_DIR` | `/data/rabbitmq/data` | Mnesia data directory |
| `RABBITMQ_LOG_DIR` | `/data/rabbitmq/logs` | Log directory |
| `RABBITMQ_CONF_DIR` | `/data/rabbitmq/conf` | Config directory |
| `RABBITMQ_ERLANG_COOKIE` | _(random)_ | Erlang cookie for clustering |
| `RABBITMQ_PLUGINS` | _(none)_ | Comma-separated list of additional plugins to enable |
| `RABBITMQ_VM_MEMORY_HIGH_WATERMARK` | _(none)_ | Memory high watermark (e.g., `0.4`) |
| `RABBITMQ_DISK_FREE_LIMIT` | _(none)_ | Disk free limit (e.g., `1GB`) |
| `RABBITMQ_FORCE_RESET` | `false` | Force reset Mnesia database on startup |

## Configuration

The entrypoint generates a default configuration at `/etc/rabbitmq/rabbitmq.conf`. To provide a custom configuration, mount a read-only file:

```bash
docker run -d \
  -v ./rabbitmq.conf:/etc/rabbitmq/rabbitmq.conf:ro \
  enfegra/rabbitmq:4.4.1
```

ConfigMap mounts are fully supported in Kubernetes.

## Running

```bash
docker run -d --name rabbitmq \
  -e RABBITMQ_DEFAULT_USER=admin \
  -e RABBITMQ_DEFAULT_PASS=secretpassword \
  -p 5672:5672 \
  -p 15672:15672 \
  enfegra/rabbitmq:4.4.1
```

Access the management UI at `http://localhost:15672`.

## License

Copyright (c) 2026 Enfegra

Licensed under the Apache License, Version 2.0. See the LICENSE file in the repository root for details.
