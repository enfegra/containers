#!/usr/bin/env bash
set -euo pipefail

ensure_passwd_entry() {
    if ! whoami >/dev/null 2>&1 && [ -w /etc/passwd ]; then
        echo "rabbitmq:x:$(id -u):0:RabbitMQ:${HOME:-/var/lib/rabbitmq}:/bin/bash" >> /etc/passwd
    fi
}

setup_rabbitmq() {
    export HOME="${HOME:-/data/rabbitmq}"
    export RABBITMQ_MNESIA_BASE="${RABBITMQ_DATA_DIR:-/data/rabbitmq/data}"
    export RABBITMQ_LOG_BASE="${RABBITMQ_LOG_DIR:-/data/rabbitmq/logs}"
    export RABBITMQ_LOGS=-

    mkdir -p "$RABBITMQ_MNESIA_BASE" "$RABBITMQ_LOG_BASE"

    if [ -d "$RABBITMQ_MNESIA_BASE" ] && [ "$(ls -A "$RABBITMQ_MNESIA_BASE" 2>/dev/null)" ]; then
        if [ "${RABBITMQ_FORCE_RESET:-false}" = "true" ]; then
            echo "WARNING: RABBITMQ_FORCE_RESET is enabled — clearing Mnesia data at $RABBITMQ_MNESIA_BASE for clean bootstrap..."
            rm -rf "${RABBITMQ_MNESIA_BASE:?}/"*
            echo "Mnesia data cleared."
        fi
    fi

    local conf="/etc/rabbitmq/rabbitmq.conf"
    if [ -f "$conf" ] && [ ! -w "$conf" ]; then
        echo "Using existing read-only config: $conf"
    else
        cat > "$conf" <<EOF
default_user = ${RABBITMQ_DEFAULT_USER:-guest}
default_pass = ${RABBITMQ_DEFAULT_PASS:-guest}
default_vhost = ${RABBITMQ_DEFAULT_VHOST:-/}
loopback_users = none
listeners.tcp.default = 5672
management.tcp.port = 15672
log.console = true
log.console.level = info
EOF

        if [ -n "${RABBITMQ_VM_MEMORY_HIGH_WATERMARK:-}" ]; then
            echo "vm_memory_high_watermark.relative = ${RABBITMQ_VM_MEMORY_HIGH_WATERMARK}" >> "$conf"
        fi

        if [ -n "${RABBITMQ_DISK_FREE_LIMIT:-}" ]; then
            echo "disk_free_limit.absolute = ${RABBITMQ_DISK_FREE_LIMIT}" >> "$conf"
        fi
    fi

    if [ -n "${RABBITMQ_PLUGINS:-}" ]; then
        for plugin in $(echo "$RABBITMQ_PLUGINS" | tr ',' ' '); do
            rabbitmq-plugins enable --offline "$plugin" 2>/dev/null || true
        done
    fi

    echo "Creating erlang cookie at $HOME/.erlang.cookie..."
    echo "${RABBITMQ_ERLANG_COOKIE:-$(head -c 32 /dev/urandom | base64)}" > "$HOME/.erlang.cookie"
    chmod 600 "$HOME/.erlang.cookie"
    echo "Setup complete."
}

if [ "$1" = "rabbitmq-server" ]; then
    ensure_passwd_entry
    setup_rabbitmq
    echo "Starting RabbitMQ server..."
    shift

    RMQ_BIN=""
    for candidate in /opt/rabbitmq/sbin/rabbitmq-server /usr/lib/rabbitmq/bin/rabbitmq-server; do
        if [ -x "$candidate" ]; then
            RMQ_BIN="$candidate"
            break
        fi
    done
    if [ -z "$RMQ_BIN" ]; then
        RMQ_BIN="$(command -v rabbitmq-server)"
    fi
    exec "$RMQ_BIN" "$@"
fi

exec "$@"
