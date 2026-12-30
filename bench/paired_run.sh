#!/bin/bash
set -euo pipefail
ip=$(docker inspect -f '{{.NetworkSettings.Networks.bitcoinstack_bitcoin.IPAddress}}' bitcoin)
for trial in warmup 1 2 3 4; do
    order="optimized stock"
    if [[ $trial = 1 || $trial = 3 ]]; then order="stock optimized"; fi
    for tree in $order; do
        for id in 618 617 619; do
            override=()
            if [ "$id" != 619 ]; then
                override=(-v "$PWD/../replay26/manifest$id:/stock/manifest:ro")
            fi
            echo "$trial $tree $id"
            docker run --rm --network bitcoinstack_bitcoin --user 101:101 --read-only \
                --cap-drop=ALL --security-opt=no-new-privileges --oom-score-adj=900 \
                -v "$PWD/$tree/hematite:/hematite:ro" \
                -v /mnt/backup-drive/bitcoin-core/blocks:/blocks:ro \
                -v /mnt/data-ssd/hematite-d5e72d0-run2/mainnet:/stock:ro \
                "${override[@]}" debian:bookworm-slim /hematite "$ip:8332"
        done
    done
done
