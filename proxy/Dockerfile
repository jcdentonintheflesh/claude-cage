# The only way out of the cage: a proxy that passes the hosts in allowlist and refuses the rest,
# your own machine and local network included.
FROM alpine:3.20
RUN apk add --no-cache tinyproxy
COPY tinyproxy.conf allowlist /etc/tinyproxy/
USER tinyproxy
CMD ["tinyproxy", "-d", "-c", "/etc/tinyproxy/tinyproxy.conf"]
