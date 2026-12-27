#!/bin/sh
# Adapted for OpenWrt 25.12.x (apk) with backwards compatibility for opkg.
# Source inspiration: Davoyan/router-xray-fakeip-installation
#
# Installs openssh-server + openssh-sftp-server, configures port 22, root login,
# password auth and SFTP subsystem, validates sshd_config, safely switches from
# dropbear to sshd WITH automatic rollback if sshd fails to start.

set -eu

log() { printf '\033[32;1m[INFO]\033[0m %s\n' "$*"; }
warn() { printf '\033[33;1m[WARN]\033[0m %s\n' "$*"; }
err() { printf '\033[31;1m[ERR]\033[0m %s\n' "$*" >&2; }

if [ "$(id -u)" -ne 0 ]; then
	err "Run as root."
	exit 1
fi

# 1. Install packages using apk (OpenWrt 25.12+) or opkg (legacy).
if command -v apk >/dev/null 2>&1; then
	log "Detected apk (OpenWrt 25.12+). Installing OpenSSH + SFTP..."
	apk update
	apk add openssh-server openssh-sftp-server
elif command -v opkg >/dev/null 2>&1; then
	log "Detected opkg. Installing OpenSSH + SFTP..."
	opkg update
	opkg install openssh-server openssh-sftp-server
else
	err "Neither apk nor opkg found."
	exit 1
fi

CONFIG_FILE="/etc/ssh/sshd_config"
if [ ! -f "$CONFIG_FILE" ]; then
	err "$CONFIG_FILE not found after installation."
	exit 1
fi

# Backup original config once.
if [ ! -f "${CONFIG_FILE}.bak" ]; then
	cp "$CONFIG_FILE" "${CONFIG_FILE}.bak"
fi

# Helper: replace existing (commented or not) directive, or append if absent.
set_sshd_opt() {
	key="$1"
	val="$2"
	if grep -qE "^#?[[:space:]]*${key}[[:space:]]+" "$CONFIG_FILE"; then
		sed -i -E "s|^#?[[:space:]]*${key}[[:space:]]+.*|${key} ${val}|" "$CONFIG_FILE"
	else
		printf '%s %s\n' "$key" "$val" >> "$CONFIG_FILE"
	fi
}

# Detect whether root currently has an empty password in /etc/shadow.
ROOT_HASH="$(awk -F: '$1 == "root" { print $2 }' /etc/shadow 2>/dev/null || true)"
if [ -z "$ROOT_HASH" ]; then
	EMPTY_PASS="yes"
	warn "Root account has NO password set! Keeping PermitEmptyPasswords yes to prevent lockout."
	warn "Run 'passwd' and then set 'PermitEmptyPasswords no' in $CONFIG_FILE."
else
	EMPTY_PASS="no"
fi

log "Configuring $CONFIG_FILE..."
set_sshd_opt "Port" "22"
set_sshd_opt "PermitRootLogin" "yes"
set_sshd_opt "PasswordAuthentication" "yes"
set_sshd_opt "PermitEmptyPasswords" "$EMPTY_PASS"

# Ensure SFTP subsystem points at installed sftp-server.
if [ -x /usr/lib/sftp-server ]; then
	SFTP_BIN="/usr/lib/sftp-server"
elif [ -x /usr/libexec/sftp-server ]; then
	SFTP_BIN="/usr/libexec/sftp-server"
else
	SFTP_BIN="internal-sftp"
fi
if grep -qE "^#?[[:space:]]*Subsystem[[:space:]]+sftp[[:space:]]+" "$CONFIG_FILE"; then
	sed -i -E "s|^#?[[:space:]]*Subsystem[[:space:]]+sftp[[:space:]]+.*|Subsystem sftp ${SFTP_BIN}|" "$CONFIG_FILE"
else
	printf 'Subsystem sftp %s\n' "$SFTP_BIN" >> "$CONFIG_FILE"
fi

# Generate host keys if missing.
if command -v ssh-keygen >/dev/null 2>&1; then
	ssh-keygen -A >/dev/null 2>&1 || true
fi

# Validate sshd configuration BEFORE stopping dropbear.
mkdir -p /var/empty
chmod 0755 /var/empty
if ! /usr/sbin/sshd -t -f "$CONFIG_FILE"; then
	err "sshd_config validation failed! Leaving dropbear active."
	exit 1
fi

DROPBEAR_WAS_RUNNING=0
if [ -x /etc/init.d/dropbear ] && /etc/init.d/dropbear running >/dev/null 2>&1; then
	DROPBEAR_WAS_RUNNING=1
fi

rollback_dropbear() {
	if [ "$DROPBEAR_WAS_RUNNING" -eq 1 ]; then
		err "sshd failed to start — restoring dropbear so SSH access is preserved!"
		/etc/init.d/dropbear start || true
	fi
}

# Stop dropbear first so port 22 is free for sshd, with automatic rollback.
if [ "$DROPBEAR_WAS_RUNNING" -eq 1 ]; then
	log "Stopping dropbear to free port 22..."
	/etc/init.d/dropbear stop
fi

/etc/init.d/sshd enable
if ! /etc/init.d/sshd restart; then
	rollback_dropbear
	exit 1
fi

sleep 2
if ! /etc/init.d/sshd running >/dev/null 2>&1 && ! pidof sshd >/dev/null 2>&1; then
	rollback_dropbear
	exit 1
fi

if [ -x /etc/init.d/dropbear ]; then
	log "Disabling dropbear..."
	/etc/init.d/dropbear disable
fi

log "OpenSSH + SFTP are running on port 22; dropbear is disabled."
log "IMPORTANT: Keep this session open and verify a NEW SSH/SFTP login before disconnecting!"
