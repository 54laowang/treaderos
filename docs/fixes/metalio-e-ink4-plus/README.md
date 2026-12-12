# Metalio E-Ink4-Plus 显示与 EPUB 修复记录

面向 Metalio E-Ink4-Plus（ESP32-S31）的固件修复归档，分支 `fix/three-issues`。
按轮次记录每轮的现象、根因、改动与验证，便于回溯参数取值的理由。

## 轮次总览

| 轮次 | 提交 | 主题 | 关键改动 |
|---|---|---|---|
| 1 | `e464e79` | 应用重载 / 背景发灰 / 字边缘毛糙 | JS 应用按归属缓存画布图集；`SETTLE_EVERY 10→5`、`ghostEvery 20→8`；单色阈值 `10→8`（此轮把正文改成二值，是后续锯齿的来源） |
| 2 | `fcbe1d2` | IDF v6.1 适配 + 上一页灰残影 | `CONFIG_ESP_WIFI_FTM_ENABLE=y`；`lcd_ll` 首参改 `group_id`；`ERASE_MAX 11→14`（GC16 39 / GL16 40 相） |
| 3 | `c714ae4` 部分 | 正文偏细 | 字重 `500→650`，深浅三档 `{650,700,750}` |
| 4 | `c714ae4` 部分 | 正文锯齿根治 | 正文从二值 `_bw` 改回 16 灰阶 `ttf_draw_text_px`，颜色用 `0x00/0xFF` |
| 5 | `e9f2e32` | 静置发灰 + 冒号 EPUB | 静置改周期刷；`SETTLE_EVERY→4`；`resolve_path()` 冒号改 URI scheme 白名单 |
| 6 | `3e01915` | calibre 重打包 EPUB 打不开 | ZIP flag 掩码 `0x080e→0x081e`，接受 bit 4（deflate 选项提示） |
| 7 | `37bc2f9` | 静置发灰（根治） | 静置全刷改 `update_display_from_white()`，`SETTLE_IDLE_MS→15000` |

## 文件

- `CHANGES-round1.txt` … `CHANGES-round7.txt`：各轮详细记录（现象、根因推导、参数取值理由、验证方式）
- `FLASH.txt`：刷机命令与「连不上时」的唯一可靠方法

## 刷机要点（务必先读 FLASH.txt）

- 走 USB-Serial/JTAG，用 `--before usb-reset`；`default-reset` 会间歇性失败
- **TreaderOS 启动早期在 `sleep_gpio` 阶段就关闭了 USB-Serial/JTAG**，app 跑起来后
  esptool 的复位信号送不进去，会一直报 `TX path down` / `No more data to read`，
  屏幕黑/白也只是没跑到显示初始化，不是变砖
- 可靠做法：USB 插着，**按住 BOOT（橙色 AI 键）不松**，同时循环 `usb-reset` 探测，
  某次复位落在按住窗口内即进 ROM 下载模式，随后 `--before no-reset` 立即写入
- 判断是否刷成：比对启动日志里的 `ELF file SHA256`，不要只看编译时间（同一分钟内可能编译多次）
