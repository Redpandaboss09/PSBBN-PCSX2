#!/usr/bin/env bash
set -eu
script_dir=$(cd "$(dirname "$0")" && pwd)
test -f "$script_dir/music-fast.c"
f=drivers/ps2/sd.c
if grep -q 'Local 44.1 kHz stereo fast path' "$f"; then
    echo 'Already patched' >&2
    exit 1
fi
for marker in PS2SD_DEFAULT_DMA_BUFSIZE PS2SD_DEFAULT_IOP_BUFSIZE 'devc->dmabufsize = fragsize * maxfrags;' 'convert into 512 bytes interleaved format' 'flush_cnvbuf(' 'preempt_disable();'; do
    grep -Fq "$marker" "$f" || { echo "Missing kernel marker: $marker" >&2; exit 1; }
done
sed -i -e 's/^#define PS2SD_DEFAULT_DMA_BUFSIZE.*/#define PS2SD_DEFAULT_DMA_BUFSIZE 128/' -e 's/^#define PS2SD_DEFAULT_IOP_BUFSIZE.*/#define PS2SD_DEFAULT_IOP_BUFSIZE 16/' -e '/devc->dmabufsize = fragsize \* maxfrags;/a\        if (speed==44100 && stereo) devc->dmabufsize = (ps2sd_max_dmabufsize / fragsize) * fragsize;' "$f"
sed -i "/^flush_cnvbuf(struct ps2sd_unit_context \*devc)/,/^}/ { /preempt_disable();/r $script_dir/music-fast.c
}" "$f"
sed -i '/\/\* convert into 512 bytes interleaved format \*\//i\    { static int shown; if (!shown) { printk("BB audio format=%d rate=%d stereo=%d dma=%d iop=%d\\n",devc->format,devc->speed,devc->stereo,devc->dmabufsize,devc->iopbufsize); shown=1; } }' "$f"
grep 'BB audio' "$f"
grep -Fq "Local 44.1 kHz stereo fast path" "$f"
