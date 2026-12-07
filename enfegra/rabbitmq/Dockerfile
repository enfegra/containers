# syntax=docker/dockerfile:1
FROM rabbitmq:4.4.1@sha256:081a2fa04e33290157429b45fd6ec58ac4ed4007d7851fdc33d9d18f626699d7

SHELL ["/bin/bash", "-o", "pipefail", "-c"]

ARG RABBITMQ_VERSION=4.4.1

LABEL org.opencontainers.image.title="rabbitmq" \
      org.opencontainers.image.description="RabbitMQ message broker" \
      org.opencontainers.image.vendor="Enfegra" \
      org.opencontainers.image.authors="platform@enfegra.net" \
      org.opencontainers.image.version="${RABBITMQ_VERSION}" \
      org.opencontainers.image.source="https://github.com/enfegra/containers" \
      org.opencontainers.image.documentation="https://github.com/enfegra/containers/tree/main/enfegra/rabbitmq"

USER root

RUN set -eux \
    && INSTALLED_VERSION="$(rabbitmqctl version 2>/dev/null | tail -1 | tr -d '[:space:]')" \
    && if [ "${INSTALLED_VERSION}" != "${RABBITMQ_VERSION}" ]; then \
         echo "ERROR: base image ships rabbitmq ${INSTALLED_VERSION}, expected ${RABBITMQ_VERSION}" >&2; \
         exit 1; \
       fi \
    && groupmod -g 1001 rabbitmq \
    && usermod -u 1001 -g 1001 -G 0 rabbitmq \
    && rabbitmq-plugins enable --offline rabbitmq_management rabbitmq_prometheus \
    && mkdir -p /data/rabbitmq/conf \
               /data/rabbitmq/data \
               /data/rabbitmq/logs \
    && chown -R 1001:0 /var/lib/rabbitmq \
                        /etc/rabbitmq \
                        /data/rabbitmq \
    && chmod -R g=u /var/lib/rabbitmq \
                    /etc/rabbitmq \
                    /data/rabbitmq \
    && chmod g=u /etc/passwd \
    && rm -f /var/lib/rabbitmq/.erlang.cookie

COPY rootfs/entrypoint.sh /usr/local/bin/entrypoint.sh
RUN chmod +x /usr/local/bin/entrypoint.sh

ENV RABBITMQ_NODE_TYPE="stats" \
    RABBITMQ_NODE_NAME="rabbit@localhost" \
    RABBITMQ_DEFAULT_USER="guest" \
    RABBITMQ_DEFAULT_PASS="guest" \
    RABBITMQ_DEFAULT_VHOST="/" \
    RABBITMQ_DATA_DIR="/data/rabbitmq/data" \
    RABBITMQ_LOG_DIR="/data/rabbitmq/logs" \
    RABBITMQ_CONF_DIR="/data/rabbitmq/conf" \
    RABBITMQ_PLUGINS="" \
    HOME="/var/lib/rabbitmq"

VOLUME ["/data/rabbitmq"]
EXPOSE 4369 5551 5552 5671 5672 15671 15672 25672

USER 1001
ENTRYPOINT ["entrypoint.sh"]
CMD ["rabbitmq-server"]
