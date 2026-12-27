# Руководство по сборке OpenWrt 25.12.7 (NanoPi R28S и ASUS RT-AC57U V2)

Этот документ содержит все проверенные параметры, ссылки, коммиты, контрольные суммы, оптимизации, решённые проблемы и чек-лист для быстрого обновления на будущие релизы OpenWrt (`25.12.8+`).

---

## 1. Репозиторий и готовые релизы

Репозиторий GitHub: **`https://github.com/powershot720is/ImageBuilder`**

| Релиз | Устройство | Профиль / Target | Состав | Размер `sysupgrade` | ABI (`vermagic`) | Run |
|---|---|---|---|---|---|---|
| [`nanopi-r28s-25.12.7-build-2`](https://github.com/powershot720is/ImageBuilder/releases/tag/nanopi-r28s-25.12.7-build-2) | FriendlyElec NanoPi R28S | `friendlyarm_nanopi-r28s` (`rockchip/armv8`) | Базовый + LuCI + отдельные `.apk` `aic8800` | `9.1 MB` (`.img.gz`) | `6.12.122-1-4efc194b1e2204eb1f0d7a0bab8995dc` (официальный) | [#52014837517](https://github.com/powershot720is/ImageBuilder/actions/runs/52014837517) |
| [`nanopi-r28s-25.12.7-full-build-2`](https://github.com/powershot720is/ImageBuilder/releases/tag/nanopi-r28s-25.12.7-full-build-2) | FriendlyElec NanoPi R28S | `friendlyarm_nanopi-r28s` (`rockchip/armv8`) | **AWG 3.1** + встроенный **AIC8800D80** + `dnsmasq-full` + модемы + доп. пакеты | `20.9 MB` (`.img.gz`) | `6.12.122-1-4efc194b1e2204eb1f0d7a0bab8995dc` (официальный) | [#52096530082](https://github.com/powershot720is/ImageBuilder/actions/runs/52096530082) |
| [`asus-rt-ac57u-v2-25.12.7-build-2`](https://github.com/powershot720is/ImageBuilder/releases/tag/asus-rt-ac57u-v2-25.12.7-build-2) | ASUS RT-AC57U V2 | `asus_rt-ac59u` (`ath79/generic`) | Базовый + LuCI + **QCN5502 Wi-Fi 2.4** | `7.44 MB` (`7 799 051` B) | `6.12.122-1-9c5b53f320d74e3c8242a04511797997` (`kmods` в релизе) | [#52025638498](https://github.com/powershot720is/ImageBuilder/actions/runs/52025638498) |
| [`asus-rt-ac57u-v2-25.12.7-full-build-1`](https://github.com/powershot720is/ImageBuilder/releases/tag/asus-rt-ac57u-v2-25.12.7-full-build-1) | ASUS RT-AC57U V2 | `asus_rt-ac59u` (`ath79/generic`) | **QCN5502** + extroot + `p910nd` + `dnsmasq-full` + модемы + **`openconnect`** (OpenSSL) + доп. пакеты | `14.00 MB` (`14 680 331` B) | `6.12.122-1-9c5b53f320d74e3c8242a04511797997` (`kmods` в релизе) | [#52094107658](https://github.com/powershot720is/ImageBuilder/actions/runs/52094107658) |
| [`asus-rt-ac57u-v2-25.12.7-awg-build-1`](https://github.com/powershot720is/ImageBuilder/releases/tag/asus-rt-ac57u-v2-25.12.7-awg-build-1) | ASUS RT-AC57U V2 | `asus_rt-ac59u` (`ath79/generic`) | **QCN5502** + extroot + `p910nd` + `dnsmasq-full` + модемы + **AWG 3.1** (вместо `openconnect`) + доп. пакеты | `13.56 MB` (`14 221 579` B) | `6.12.122-1-9c5b53f320d74e3c8242a04511797997` (`kmods` в релизе) | [#52102637025](https://github.com/powershot720is/ImageBuilder/actions/runs/52102637025) |

---

## 2. Проверенные константы OpenWrt 25.12.7

- **Ревизия (`version.buildinfo`):** `r33553-be3d18fc70`
- **Тег / коммит:** `v25.12.7` / `9b2171e9c4934faed2e074f9075c26686b55b505`
- **Ядро Linux:** `6.12.122` (`LINUX_KERNEL_HASH-6.12.122 = 9996dbb27157f37ead16b49d64fef540a5a49e87165aeb129dd088d1dfc18f3a`)
- **`mac80211` backports:** `6.18.67` (в 25.12.5 был `6.18.26`, в 25.12.6 — `6.18.55`)

### Target: `rockchip/armv8` (NanoPi R28S)
- **Официальный ABI:** `6.12.122-1-4efc194b1e2204eb1f0d7a0bab8995dc`
- **SDK:** `openwrt-sdk-25.12.7-rockchip-armv8_gcc-14.3.0_musl.Linux-x86_64.tar.zst`
  - **SHA256:** `01c88a082e5507887663607cb732f4392219375717ed31358ea67eb2e5f59f9c`
- **`config.buildinfo` SHA256:** `7fbf82421ba330c779f44ccad988739737062ac3dd8dfe75f79824e21d192fc8`
- **Поддержка R28S (отсутствует в `v25.12.7`):**
  - Патчи из `akorshun/openwrt` коммит `3776704f` (уже включает фикс сброса PHY через MAC, номера `166` и `167` не конфликтуют с `165`):
    - `166-arm64-dts-rockchip-Add-FriendlyElec-NanoPi-R28S.patch` — SHA256: `fd88b6b8ecec7f40b1d83f846b30ba21063813496b6c3f1265046ce9b4dddc47`
    - `167-arm64-dts-rockchip-Update-LED-properties-for-NanoPi-R28S.patch` — SHA256: `306b690155d93031bdb28353b1bd969f3919d0bf7f9cf7265e6cf3a51a5c9e16`
  - Правки дерева (`uboot-rockchip/Makefile` → `generic-rk3528`, `01_leds`, `02_network` LAN=`eth1`/WAN=`eth0`, `armv8.mk` `DEVICE_PACKAGES := kmod-r8169`) применяются встроенным Python-скриптом с проверкой уникальности якорей.
- **Wi-Fi 6 / BT (AIC8800D80 SDIO):** `https://github.com/akorshun/aic8800-openwrt` (ветка `master`, `radxa-pkg/aic8800` @ `89f865b8`).
  - **ВАЖНО:** 4 патча (`020-wireless-6.16`, `030-update-firmware-path`, `050-log-level`, `080-fix-export-symbols-conflict`) имеют **CRLF** окончания строк — клонировать строго с `-c core.autocrlf=false`!
  - Проверено: чисто собирается против `mac80211 6.18.67` и Linux `6.12.122`.

### Target: `ath79/generic` (ASUS RT-AC57U V2)
- **Профиль OpenWrt:** `asus_rt-ac59u` (`DEVICE_ALT3_MODEL := RT-AC57U`, `DEVICE_ALT3_VARIANT := v2`)
- **Лимит флэш-памяти:** `IMAGE_SIZE := 16000k` (`16 384 000` байт)
- **Официальный ABI билдбота:** `6.12.122-1-22ab42ff01a919b2acd94f7f9a9b8952`
- **Фактический ABI одиночной сборки:** `6.12.122-1-9c5b53f320d74e3c8242a04511797997` (из-за отсутствия `CONFIG_TARGET_ALL_PROFILES=y` на `ath79/generic`).
- **`config.buildinfo` SHA256:** `1d1ddf792d034af47e444c07c461acdb344fad07bf807425bbc7db502b5f460f`
- **Патч QCN5502 Wi-Fi 2.4 ГГц (PR #24342 / #9389):**
  - URL: `https://github.com/deralmas/openwrt/commit/ad406930f4bce6f9be25f857214fcfd56a028425.patch`
  - SHA256: `0447351a7cca9c85948b035bdcf1c43b05f092bc11873cd2d48c27e1be5e4c54`
  - Исключаются из `git apply`: `package/kernel/mac80211/Makefile` и `package/network/config/wifi-scripts/Makefile` (в них между `25.12.6` и `25.12.7` сдвинулся `PKG_RELEASE`). Вместо этого `PKG_RELEASE` инкрементируется на `+1` Python-скриптом.
  - **ВАЖНО:** не перезаписывайте `kmod-ath9k` и `wifi-scripts` стоковыми пакетами из официального фида — иначе пропадёт Wi-Fi 2.4 ГГц QCN5502!

### AmneziaWG 3.1
- Репозиторий: `https://github.com/Slava-Shchipunov/awg-openwrt`
- Зафиксированный коммит: `7125b719f73e34e45432a6c4fa34f28eec35a05c` (`kmod-amneziawg` `v3.1.20261113-02`, `amneziawg-tools` `v3.1.20260812`, `luci-proto-amneziawg` `v3.1.0`)
- Интеграция: копировать три каталога в `openwrt/package/` **после** `./scripts/feeds install -a` и **до** `make defconfig`.

---

## 3. Все workflow в репозитории

- `.github/workflows/nanopi-r28s-25.12.7.yml` — NanoPi R28S базовый + отдельная джоба `build-aic8800`
- `.github/workflows/nanopi-r28s-25.12.7-full.yml` — NanoPi R28S FULL (AWG 3.1 + встроенный AIC8800 + `dnsmasq-full` + модемы + `xtables-nft`, `kmod-ath9k-htc`, `ath9k-htc-firmware`, `nano`, `ttyd`, `luci-app-ttyd`, `socat`, `luci-app-advanced-reboot`, `htop`, `openconnect`, `luci-proto-openconnect`, `curl`, `ethtool`, `parted`, `losetup`, `resize2fs`, `blkid`, `kmod-nft-tproxy`)
- `.github/workflows/asus-rt-ac57u-v2-25.12.7.yml` — ASUS RT-AC57U V2 базовый + QCN5502
- `.github/workflows/asus-rt-ac57u-v2-25.12.7-full.yml` — ASUS RT-AC57U V2 FULL (QCN5502 + extroot + `p910nd` + `dnsmasq-full` + модемы + `openconnect` OpenSSL + доп. пакеты)
- `.github/workflows/asus-rt-ac57u-v2-25.12.7-awg.yml` — ASUS RT-AC57U V2 AWG 3.1 (замена `openconnect`/`luci-proto-openconnect` на AWG 3.1, экономия ~459 КБ флэш-памяти)

---

## 4. Адаптированные скрипты для роутера (OpenWrt 25.12.x / `apk`)

Исходный репозиторий: `Davoyan/router-xray-fakeip-installation`.

```sh
# 1. Установка OpenSSH + SFTP и безопасное отключение dropbear (с автооткатом при сбое)
wget -qO- https://raw.githubusercontent.com/powershot720is/ImageBuilder/main/scripts/install-ssh-sftp-and-disable-dropbear.sh | sh

# 2. Полное отключение IPv6 (lan, wan, wan6, odhcpd, sysctl.d, filter_aaaa)
wget -qO- https://raw.githubusercontent.com/powershot720is/ImageBuilder/main/scripts/disable-ipv6-full.sh | sh
```

**На NanoPi R28S (базовый релиз) для включения Wi-Fi/BT:**
```sh
apk add --allow-untrusted ./aic8800-sdio-firmware-*.apk ./kmod-aic8800-sdio-*.apk
apk add wpad-basic-mbedtls
reboot
```

---

## 5. Решённые проблемы и уроки (чтобы не наступать дважды)

1. **Зависание `apt-get` на GitHub Actions runner (`build-aic8800` в `#52012544063`):**
   Всегда использовать `timeout-minutes: 10` на шаге установки зависимостей и флаги `-o Acquire::http::Timeout=30 -o Acquire::https::Timeout=30 -o Acquire::Retries=3` с циклом из 3 попыток и проверкой флага `ok=1`.
2. **Экономия флэш-памяти на 16 МБ (`asus_rt-ac59u`):**
   `ttyd` тянет `libopenssl3`, а `openconnect` по умолчанию тянет `libgnutls` (~800 КБ + `libtasn1` + `libnettle8` + `libgmp10`). Переключение `CONFIG_OPENCONNECT_OPENSSL=y` / `# CONFIG_OPENCONNECT_GNUTLS is not set` экономит ~1.1 МБ. Замена `openconnect` на AWG 3.1 экономит ещё ~459 КБ.
3. **`vermagic` на `ath79/generic`:**
   Одиночный профиль `asus_rt-ac59u` (без `CONFIG_TARGET_ALL_PROFILES=y`) даёт свой `vermagic` (`9c5b53f3...`), поэтому проверка сделана информационной (`Record vermagic` → `$GITHUB_ENV`), а `kmods-*.tar.gz` собирается и прикладывается к релизу.
4. **`luci-i18n-amneziawg-ru` в `defconfig` (R28S FULL `#52095682254`):**
   Не выбирается как `=y` при копировании `luci-proto-amneziawg` в `package/` без `CONFIG_LUCI_LANG_ru=y`; исключён из обязательных проверок.
5. **Оригинальные скрипты `Davoyan`:**
   - В OpenWrt 25.12 используется `apk`, а не `opkg`.
   - В OpenWrt BusyBox `ash` используйте `wget -qO- URL | sh`, а не `sh <(wget ...)`.
   - В `install-ssh-sftp-and-disable-dropbear.sh` нужно останавливать `dropbear` **до** запуска `sshd` на порту `22`, проверять `sshd -t` и иметь автооткат на `dropbear`.
6. **Ориентиры времени сборки на `ubuntu-24.04`:**
   - `build-aic8800` (официальный SDK): ~30–36 мин (лимит `timeout-minutes: 45`, лучше держать `60–90` при запасе).
   - `rockchip/armv8` (NanoPi R28S): ~1 ч 25 мин – 1 ч 50 мин.
   - `ath79/generic` (ASUS RT-AC57U V2): ~1 ч 10 мин – 1 ч 55 мин.

---

## 6. Чек-лист обновления на будущий релиз (например, `25.12.8`)

1. Обновить `OPENWRT_VERSION`, `OPENWRT_TAG`, `OPENWRT_BASE_COMMIT` (коммит тега `v25.12.x` в `openwrt/openwrt`).
2. Обновить `CONFIG_VERSION_REPO`, `CONFIG_BUILDINFO_URL`, `CONFIG_BUILDINFO_SHA256`.
3. Получить новый `EXPECTED_KERNEL` и `EXPECTED_VERMAGIC` из:
   - `https://downloads.openwrt.org/releases/<ver>/targets/rockchip/armv8/kmods/`
   - `https://downloads.openwrt.org/releases/<ver>/targets/ath79/generic/kmods/`
4. Обновить `SDK_URL`, `SDK_SHA256`, `SDK_DIR` для `rockchip/armv8`.
5. Проверить, не добавили ли `friendlyarm_nanopi-r28s` в официальный `v25.12.x` (и не пересекаются ли номера патчей `166`/`167`).
6. Проверить, не влит ли PR `#24342` (QCN5502) в `v25.12.x` (и чисто ли применяется `ad406930f4.patch`).
7. Проверить последний коммит/релиз `Slava-Shchipunov/awg-openwrt` и `akorshun/aic8800-openwrt`.
8. Запустить `workflow_dispatch` (или пушнуть теги `*-25.12.x-r1`).
