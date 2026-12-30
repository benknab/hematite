#!/bin/bash
set -euo pipefail
ip=$(docker inspect -f '{{.NetworkSettings.Networks.bitcoinstack_bitcoin.IPAddress}}' bitcoin)
node=$(docker inspect -f '{{range .Mounts}}{{if eq .Destination "/home/bitcoin/.bitcoin"}}{{.Source}}{{end}}{{end}}' bitcoin)
docker run --rm --name hematite-recovery --network bitcoinstack_bitcoin --user 101:101 \
    --read-only --tmpfs /tmp --cap-drop=ALL --security-opt=no-new-privileges --oom-score-adj=900 \
    -v "$PWD/../tip26/hematite:/hematite:ro" -v "$PWD/recover.py:/recover.py:ro" \
    -v "$PWD/wallet.py:/wallet.py:ro" -v "$PWD/cases.json:/cases.json:ro" \
    -v /mnt/backup-drive/bitcoin-core/blocks:/blocks:ro -v "$node/.cookie:/node/.cookie:ro" \
    -v /mnt/data-ssd/hematite-19eb5c7-undo/mainnet:/stock:ro \
    python:3.13-slim-bookworm python -B /recover.py "$ip:8332"
