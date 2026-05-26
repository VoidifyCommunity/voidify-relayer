# syntax=docker/dockerfile:1.7
FROM node:24

RUN apt-get update \
  && apt-get install -y --no-install-recommends ca-certificates python3 make g++ \
  && rm -rf /var/lib/apt/lists/*

RUN npm install -g @voidifydao/sdk@2.1.0

WORKDIR /var/lib/voidify

COPY relayer/entrypoint.sh /usr/local/bin/voidify-relayer-entrypoint
RUN chmod +x /usr/local/bin/voidify-relayer-entrypoint

ENV RELAYER_CONFIG_PATH=/var/lib/voidify/relayer.json
ENV RELAYER_HOST=0.0.0.0
ENV RELAYER_PORT=3002

ENTRYPOINT ["voidify-relayer-entrypoint"]
