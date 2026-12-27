#!/bin/sh
# Adapted for OpenWrt 25.12.x (safe UCI commits, sysctl.d, wan6 handling).
# Source inspiration: Davoyan/router-xray-fakeip-installation
#
# Disables IPv6 across network interfaces (lan, wan, wan6), DHCPv6/RA/NDP,
# odhcpd, sysctl (persisted in /etc/sysctl.d/99-disable-ipv6.conf), and
# filters AAAA records in dnsmasq.

set -eu

log() { printf '\033[32;1m[INFO]\033[0m %s\n' "$*"; }
warn() { printf '\033[33;1m[WARN]\033[0m %s\n' "$*"; }
err() { printf '\033[31;1m[ERR]\033[0m %s\n' "$*" >&2; }

if [ "$(id -u)" -ne 0 ]; then
	err "Run as root."
	exit 1
fi

# 1. Disable IPv6 in UCI network config.
log "Disabling IPv6 in network configuration..."
uci set network.lan.ipv6='0'
uci -q delete network.lan.ip6assign || true
uci set network.lan.delegate='0'

if uci -q get network.wan >/dev/null 2>&1; then
	uci set network.wan.ipv6='0'
fi

if uci -q get network.wan6 >/dev/null 2>&1; then
	uci set network.wan6.disabled='1'
fi

uci -q delete network.globals.ula_prefix || true

# 2. Disable DHCPv6, RA, and NDP on LAN.
log "Disabling DHCPv6 / RA / NDP on LAN..."
uci set dhcp.lan.dhcpv6='disabled'
uci set dhcp.lan.ra='disabled'
uci set dhcp.lan.ndp='disabled'
uci -q delete dhcp.lan.ra_flags || true

# 3. Filter AAAA DNS records in dnsmasq / dnsmasq-full.
if uci -q get dhcp.@dnsmasq[0] >/dev/null 2>&1; then
	log "Enabling filter_aaaa in dnsmasq..."
	uci set dhcp.@dnsmasq[0].filter_aaaa='1'
else
	warn "dhcp.@dnsmasq[0] not found; skipping filter_aaaa."
fi

# Commit only the sections we modified.
uci commit network
uci commit dhcp

# 4. Stop and disable odhcpd (if present).
if [ -x /etc/init.d/odhcpd ]; then
	log "Stopping and disabling odhcpd..."
	/etc/init.d/odhcpd stop || true
	/etc/init.d/odhcpd disable || true
fi

# 5. Disable IPv6 via sysctl (persist cleanly in /etc/sysctl.d/).
SYSCTL_FILE="/etc/sysctl.d/99-disable-ipv6.conf"
mkdir -p /etc/sysctl.d
cat > "$SYSCTL_FILE" <<'EOF'
net.ipv6.conf.all.disable_ipv6=1
net.ipv6.conf.default.disable_ipv6=1
net.ipv6.conf.lo.disable_ipv6=1
EOF

# Remove duplicate lines if previously added to /etc/sysctl.conf.
if [ -f /etc/sysctl.conf ]; then
	sed -i '/^net\.ipv6\.conf\.\(all\|default\|lo\)\.disable_ipv6=/d' /etc/sysctl.conf
fi

if [ -d /proc/sys/net/ipv6 ]; then
	log "Applying sysctl settings..."
	sysctl -w net.ipv6.conf.all.disable_ipv6=1 >/dev/null || true
	sysctl -w net.ipv6.conf.default.disable_ipv6=1 >/dev/null || true
	sysctl -w net.ipv6.conf.lo.disable_ipv6=1 >/dev/null || true
	sysctl -p "$SYSCTL_FILE" >/dev/null || true
else
	warn "/proc/sys/net/ipv6 not present (IPv6 already disabled in kernel)."
fi

# 6. Clean ::1 from /etc/resolv.conf if it is a regular file and reload dnsmasq.
if [ -f /etc/resolv.conf ] && [ ! -L /etc/resolv.conf ]; then
	sed -i '/::1/d' /etc/resolv.conf || true
fi

if [ -x /etc/init.d/dnsmasq ]; then
	log "Restarting dnsmasq..."
	/etc/init.d/dnsmasq restart || true
fi

log "IPv6 disabled. Reboot the router to apply all changes cleanly."
