#!/usr/bin/env bash
set -euo pipefail
OUT=${OUT:-build/render}
GAMMA=${GAMMA:-0.6}
OBJ=build/render-obj-g${GAMMA}
mkdir -p "$OUT" "$OBJ" build/sdcard/TreaderOS
INC="-Icomponents/tos_i18n/include -Icomponents/tos_book/include -Icomponents/tos_pkg/include -Icomponents/tos_book -Icomponents/tos_book/vendor -Icomponents/pinyin_ime/include -Itools/render/stubs -Idrivers/epdiy/src -Idrivers/epdiy/include -Icomponents/tos_ui/include -Icomponents/tos_font/include -Icomponents/tos_mem/include -Icomponents/tos_font -Imain/demo"
CFLAGS="-std=gnu11 -O1 -g -w -include tools/render/host_fs.h -DTTF_COVER_GAMMA=${GAMMA}f"
if [ "$(uname -s)" = Darwin ]; then
    python3 tools/render/embed_macos.py components/tos_font/assets/builtin.ttf builtin_ttf "$OBJ/builtin_ttf.o"
    python3 tools/render/embed_macos.py sdcard/ime/pinyin-v1.bin pinyin_v1_bin "$OBJ/pinyin_lexicon.o"
else
    CFLAGS="$CFLAGS -fno-pie -no-pie"
    (cd components/tos_font/assets && ld -r -b binary -o "../../../$OBJ/builtin_ttf.o" builtin.ttf)
    (cd sdcard/ime && ld -r -b binary -o "../../$OBJ/pinyin_lexicon.o" pinyin-v1.bin)
fi
# 拼音词库和设备一样编进程序（内置词库）。/ The pinyin lexicon is built in, as on the device.
CFLAGS="$CFLAGS -DPINYIN_IME_BUILTIN=1"
if [ "${TOS_APPS_ONLY:-0}" != 1 ]; then
gcc $CFLAGS $INC tools/render/render.c components/tos_ui/tos_ui.c components/tos_ui/tos_icons.c components/tos_ui/tos_xfer.c components/tos_ui/tos_wall.c components/tos_ui/tos_pack.c components/tos_ui/tos_canvas.c components/tos_ui/tos_tarot.c components/tos_ui/tos_frame.c components/tos_ui/tos_kbd.c components/tos_pkg/zip_reader.c \
    components/pinyin_ime/pinyin_ime.c components/tos_font/ttf_font.c components/tos_i18n/tos_i18n.c components/tos_i18n/tos_i18n_table.c \
    components/tos_book/book_source.c components/tos_book/book_txt.c components/tos_book/book_epub.c components/tos_book/book_cover_epub.c \
    components/tos_book/book_image.c tools/render/book_jpegdec_host.c components/tos_book/vendor/tjpgd.c \
    components/tos_book/html_text.c \
    components/tos_book/book_layout.c components/tos_book/gbk.c components/tos_ui/tos_read.c components/tos_ui/vendor/qrcodegen.c \
    main/demo/tos_demo.c "$OBJ/builtin_ttf.o" "$OBJ/pinyin_lexicon.o" -lz -lm -o "$OBJ/render"
"$OBJ/render" "$OUT"

fi
