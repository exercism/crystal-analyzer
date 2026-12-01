FROM crystallang/crystal:1.22.3-alpine AS builder

# install packages required to run the representer
RUN apk add --no-cache bash coreutils yaml-dev musl-dev make

# install packages required to run the representer
COPY shard.lock shard.yml ./
RUN shards install

COPY . .

RUN ./bin/build.sh

WORKDIR /lib/ameba

RUN make clean && make

FROM alpine:3.24.4@sha256:f59abe656b692d901e184be3445e084786602108599d2a51d229c0f5a48c71bf

RUN apk add --update --no-cache --force-overwrite pcre2-dev bash jq coreutils libgcc yaml libevent gc
WORKDIR /opt/analyzer

COPY . .
COPY --from=builder /lib/ameba/bin/ameba bin/ameba
COPY --from=builder /bin/analyzer bin/analyzer

ENTRYPOINT ["/opt/analyzer/bin/run.sh"]
