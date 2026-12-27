# OpenWrt 25.12.7 — NanoPi R28S & ASUS RT-AC57U V2

Полная документация по всем параметрам, патчам, хэшам, оптимизациям и чек-лист обновления на будущие релизы: **[BUILD_GUIDE_25.12.7.md](BUILD_GUIDE_25.12.7.md)**.

## Готовые автономные GitHub Actions workflows

Все файлы настроены и проверены на реальных сборках в [`powershot720is/ImageBuilder`](https://github.com/powershot720is/ImageBuilder/releases):

- `nanopi-r28s-25.12.7.yml` — FriendlyElec NanoPi R28S (базовый + отдельные `.apk` `aic8800`)
- `nanopi-r28s-25.12.7-full.yml` — FriendlyElec NanoPi R28S FULL (**AWG 3.1** + встроенный **AIC8800** + `dnsmasq-full` + USB-модемы + доп. пакеты)
- `asus-rt-ac57u-v2-25.12.7.yml` — ASUS RT-AC57U V2 / `asus_rt-ac59u` (базовый + **QCN5502 Wi-Fi 2.4 ГГц**)
- `asus-rt-ac57u-v2-25.12.7-full.yml` — ASUS RT-AC57U V2 FULL (**QCN5502** + extroot + `p910nd` + `dnsmasq-full` + USB-модемы + `openconnect` OpenSSL + доп. пакеты, **14.00 MB / 16000k**)
- `asus-rt-ac57u-v2-25.12.7-awg.yml` — ASUS RT-AC57U V2 AWG 3.1 (то же, но **AWG 3.1** вместо `openconnect`, **13.56 MB / 16000k**)

## Адаптированные скрипты для роутера (`scripts/`)

- `scripts/install-ssh-sftp-and-disable-dropbear.sh` — OpenSSH + SFTP и безопасное отключение Dropbear (`apk`/`opkg`, валидация `sshd -t`, автооткат)
- `scripts/disable-ipv6-full.sh` — полное отключение IPv6 (`lan`, `wan`, `wan6`, `odhcpd`, `/etc/sysctl.d/99-disable-ipv6.conf`, `filter_aaaa`)

## История переписки

- `conversation_history/transcript.jsonl` — полная копия журнала переписки (проверена на отсутствие токенов)
- `conversation_history/CONVERSATION_SUMMARY.md` — краткая хронология всех запросов, решений и результатов

## Справочные файлы из первой итерации (вариант для форка)

- `openwrt/` — overlay-файлы для форка `akorshun/openwrt` на базе `v25.12.7`
- `aic8800-openwrt/` — standalone workflow для форка `akorshun/aic8800-openwrt`
