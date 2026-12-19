FROM golang:1.27.3-alpine AS build
ARG MIKA_REF=v0.1.68
RUN apk add --no-cache git ca-certificates
WORKDIR /src
RUN git clone --depth 1 --branch "${MIKA_REF}" https://github.com/wangzan101/Mika.git /repo \
    && cp -r /repo/companions/relay/. /src/
RUN go mod download \
    && go test ./... \
    && CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/mika-relay . \
    && mkdir -p /out/data && chown 10001:10001 /out/data

FROM alpine:3.21
RUN apk add --no-cache ca-certificates
COPY --from=build /out/mika-relay /mika-relay
COPY --from=build --chown=10001:10001 /out/data /data
COPY --from=build /src/LICENSE.coder-websocket.txt /licenses/coder-websocket.txt
COPY --from=build /src/LICENSE /src/NOTICE /licenses/
COPY entrypoint.sh /entrypoint.sh
RUN sed -i 's/\r$//' /entrypoint.sh && chmod 0755 /entrypoint.sh
USER 10001:10001
VOLUME ["/data"]
EXPOSE 8787
ENTRYPOINT ["/entrypoint.sh"]