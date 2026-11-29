#!/bin/sh
# Dispatch the vgi-anthropic image into one of its transports:
#   http   (default) HTTP server on $PORT (/health + VGI RPC)
#   stdio            a worker DuckDB spawns over stdio (on-host execution)
#   *                exec'd verbatim (debug escape hatch)
set -e
case "${1:-http}" in
  http)  [ $# -gt 0 ] && shift; exec vgi-anthropic-http --host 0.0.0.0 --port "${PORT:-8000}" "$@" ;;
  stdio) shift; exec vgi-anthropic "$@" ;;
  *)     exec "$@" ;;
esac
