# RabbitMQ

Production-ready RabbitMQ message broker container image. Includes the management UI and Prometheus metrics plugins enabled by default. Designed for Kubernetes and container orchestration platforms.

## Build

```bash
docker build -t enfegra/rabbitmq:4.4.1 .
```

## Quick Start

```bash
docker run -d --name rabbitmq \
  -e RABBITMQ_DEFAULT_USER=admin \
  -e RABBITMQ_DEFAULT_PASS=secretpassword \
  -p 5672:5672 \
  -p 15672:15672 \
  enfegra/rabbitmq:4.4.1
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `RABBITMQ_DEFAULT_USER` | `guest` | Default username |
| `RABBITMQ_DEFAULT_PASS` | `guest` | Default password |
| `RABBITMQ_DEFAULT_VHOST` | `/` | Default virtual host |
| `RABBITMQ_NODE_TYPE` | `stats` | Node type for clustering |
| `RABBITMQ_NODE_NAME` | `rabbit@localhost` | Erlang node name |
| `RABBITMQ_DATA_DIR` | `/data/rabbitmq/data` | Mnesia data directory |
| `RABBITMQ_LOG_DIR` | `/data/rabbitmq/logs` | Log directory |
| `RABBITMQ_CONF_DIR` | `/data/rabbitmq/conf` | Configuration directory |
| `RABBITMQ_ERLANG_COOKIE` | _(random)_ | Erlang cookie for clustering |
| `RABBITMQ_PLUGINS` | _(none)_ | Comma-separated list of plugins to enable |
| `RABBITMQ_VM_MEMORY_HIGH_WATERMARK` | _(none)_ | Memory high watermark (e.g., `0.4`) |
| `RABBITMQ_DISK_FREE_LIMIT` | _(none)_ | Disk free limit (e.g., `1GB`) |
| `RABBITMQ_FORCE_RESET` | `false` | Clear Mnesia data on startup for version upgrades |

## Exposed Ports

| Port | Description |
|------|-------------|
| `5672` | AMQP protocol |
| `5671` | AMQP over TLS |
| `15672` | Management UI / HTTP API |
| `15671` | Management UI over TLS |
| `4369` | EPMD (Erlang peer discovery) |
| `25672` | Inter-node communication |
| `5551` | Stream protocol |
| `5552` | Stream protocol over TLS |

## Data Persistence

Data is stored in `/data/rabbitmq/`. Mount a persistent volume to retain data:

```bash
docker run -d -v rabbitmq-data:/data/rabbitmq \
  enfegra/rabbitmq:4.4.1
```

## Configuration

The entrypoint generates `/etc/rabbitmq/rabbitmq.conf` with default settings. To use a custom configuration, mount it as read-only:

```bash
docker run -d -v ./rabbitmq.conf:/etc/rabbitmq/rabbitmq.conf:ro \
  enfegra/rabbitmq:4.4.1
```

This is fully compatible with Kubernetes ConfigMap mounts.

## OpenShift & Arbitrary UIDs

The image supports running with arbitrary user IDs (required by OpenShift). The entrypoint:
- Automatically registers passwd entries for non-standard UIDs
- Sets up proper permissions for group 0 (root group) write access
- Maintains Erlang cookie generation and cluster support

## License

Apache-2.0
