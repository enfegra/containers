# RabbitMQ

Production-ready RabbitMQ message broker image based on official upstream. Includes the management UI and Prometheus metrics plugins enabled by default. Designed for Kubernetes and cloud-native environments.

## Build

```bash
docker build -t enfegra/rabbitmq:4.4.1 .
```

## Supported Tags

- `4.4.1`

## Quick Start

```bash
docker run -d --name rabbitmq \
  -e RABBITMQ_DEFAULT_USER=admin \
  -e RABBITMQ_DEFAULT_PASS=secretpassword \
  enfegra/rabbitmq:4.4.1
```

## Environment Variables

| Variable | Default | Description |
|----------|---------|-------------|
| `RABBITMQ_DEFAULT_USER` | `guest` | Default username |
| `RABBITMQ_DEFAULT_PASS` | `guest` | Default password |
| `RABBITMQ_DEFAULT_VHOST` | `/` | Default virtual host |
| `RABBITMQ_NODE_TYPE` | `stats` | Node type |
| `RABBITMQ_NODE_NAME` | `rabbit@localhost` | Erlang node name |
| `RABBITMQ_DATA_DIR` | `/data/rabbitmq/data` | Path to the Mnesia data directory |
| `RABBITMQ_LOG_DIR` | `/data/rabbitmq/logs` | Path to the log directory |
| `RABBITMQ_CONF_DIR` | `/data/rabbitmq/conf` | Path to the config directory |
| `RABBITMQ_ERLANG_COOKIE` | _(random)_ | Erlang cookie for clustering |
| `RABBITMQ_PLUGINS` | _(none)_ | Comma-separated list of additional plugins to enable |
| `RABBITMQ_VM_MEMORY_HIGH_WATERMARK` | _(none)_ | Memory watermark (e.g., `0.4`) |
| `RABBITMQ_DISK_FREE_LIMIT` | _(none)_ | Disk free limit (e.g., `1GB`) |
| `RABBITMQ_FORCE_RESET` | `false` | Force reset Mnesia data for clean bootstrap |

## Ports

| Port | Description |
|------|-------------|
| `5672` | AMQP protocol |
| `15672` | Management UI / HTTP API |
| `4369` | EPMD (Erlang peer discovery) |
| `25672` | Inter-node communication |
| `5671` | AMQP over TLS |
| `15671` | Management UI over TLS |
| `5551` | AMQP Stream |
| `5552` | AMQP Stream with TLS |

## Data Persistence

Data is stored in `/data/rabbitmq/`. Mount a volume to persist data:

```bash
docker run -d -v rabbitmq-data:/data/rabbitmq enfegra/rabbitmq:4.4.1
```

## Configuration

The entrypoint generates a config at `/etc/rabbitmq/rabbitmq.conf`. To provide your own config, mount it read-only:

```bash
docker run -d -v ./rabbitmq.conf:/etc/rabbitmq/rabbitmq.conf:ro enfegra/rabbitmq:4.4.1
```

Read-only ConfigMap mounts are fully supported for Kubernetes deployments.

## Kubernetes Integration

Fully compatible with Kubernetes deployments including arbitrary user IDs and OpenShift environments. Supports ConfigMap-based configuration mounts.

## License

Apache-2.0
