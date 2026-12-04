#!/usr/bin/env bash
set -Eeuo pipefail

VERSION="2.0.0"
REPORT="${1:-}"
WARN_DISK=80
FAIL_DISK=95
WARN_MEM=10
FAIL_MEM=5
EXIT_CODE=0

TMP_REPORT=$(mktemp)
trap 'rm -f "$TMP_REPORT"' EXIT

pass() {
    printf '[PASS] %s\n' "$*"
}

warn() {
    printf '[WARN] %s\n' "$*"
    [[ "$EXIT_CODE" -ge 1 ]] || EXIT_CODE=1
}

fail() {
    printf '[FAIL] %s\n' "$*"
    EXIT_CODE=2
}

section() {
    printf '\n========== %s ==========\n' "$1"
}

check_disk() {
    local mount="$1"
    local line usage

    if ! mountpoint -q "$mount" 2>/dev/null && [[ "$mount" == "/mnt/hdd" ]]; then
        warn "$mount is not a mount point"
        return
    fi

    if ! line=$(df -P "$mount" 2>/dev/null | awk 'NR==2 {print $5}'); then
        warn "Cannot inspect disk: $mount"
        return
    fi

    usage="${line%%%}"

    if [[ ! "$usage" =~ ^[0-9]+$ ]]; then
        warn "Cannot determine disk usage: $mount"
        return
    fi

    if (( usage >= FAIL_DISK )); then
        fail "$mount disk usage is ${usage}% (critical threshold: ${FAIL_DISK}%)"
    elif (( usage >= WARN_DISK )); then
        warn "$mount disk usage is ${usage}% (warning threshold: ${WARN_DISK}%)"
    else
        pass "$mount disk usage is ${usage}%"
    fi
}

check_memory() {
    local values total available percent

    if [[ ! -r /proc/meminfo ]]; then
        warn "Cannot read /proc/meminfo"
        return
    fi

    values=$(awk '
        /^MemTotal:/ {total=$2}
        /^MemAvailable:/ {available=$2}
        END {if (total>0) print total, available}
    ' /proc/meminfo)

    read -r total available <<< "$values"

    if [[ -z "${total:-}" || -z "${available:-}" || "$total" -eq 0 ]]; then
        warn "Cannot calculate available memory"
        return
    fi

    percent=$((available * 100 / total))

    if (( percent < FAIL_MEM )); then
        fail "Available RAM is ${percent}% (critical threshold: ${FAIL_MEM}%)"
    elif (( percent < WARN_MEM )); then
        warn "Available RAM is ${percent}% (warning threshold: ${WARN_MEM}%)"
    else
        pass "Available RAM is ${percent}%"
    fi
}

check_services() {
    local result

    if ! command -v systemctl >/dev/null 2>&1; then
        warn "systemctl is unavailable"
        return
    fi

    if ! result=$(systemctl list-units --failed --no-legend --plain 2>&1); then
        warn "Could not inspect failed systemd services: $result"
        return
    fi

    if [[ -z "${result//[[:space:]]/}" ]]; then
        pass "No failed systemd services detected"
    else
        fail "Failed systemd services detected:"
        printf '%s\n' "$result"
    fi
}

run_checks() {
    section "LINUX SERVER HEALTH CHECK"
    echo "Version: $VERSION"
    echo "Generated: $(date -Is)"
    echo "Hostname: $(hostname)"
    echo "Operating system: $(uname -s)"
    echo "Kernel: $(uname -r)"

    section "SYSTEM INFORMATION"
    uptime 2>&1 || warn "Cannot read uptime"

    section "DISK HEALTH"
    df -h / /mnt/hdd 2>/dev/null || df -h /
    check_disk "/"
    if [[ -e /mnt/hdd ]]; then
        check_disk "/mnt/hdd"
    fi

    section "MEMORY"
    free -h 2>&1 || warn "Cannot read memory information"
    check_memory

    section "CPU"
    grep -m1 "model name" /proc/cpuinfo 2>/dev/null || \
        warn "CPU model information unavailable"

    section "SYSTEMD SERVICES"
    check_services

    section "NETWORK INTERFACES"
    if command -v ip >/dev/null 2>&1; then
        ip -brief address 2>&1 || warn "Cannot inspect network interfaces"
    else
        warn "ip command is unavailable"
    fi

    section "FILESYSTEM SUMMARY"
    df -h 2>&1 || warn "Cannot list filesystems"

    section "FINAL RESULT"
    case "$EXIT_CODE" in
        0) echo "OVERALL STATUS: PASS" ;;
        1) echo "OVERALL STATUS: WARN" ;;
        2) echo "OVERALL STATUS: FAIL" ;;
    esac

    echo "Exit code: $EXIT_CODE"
    echo "End: $(date -Is)"
}

run_checks > "$TMP_REPORT"

if [[ -n "$REPORT" ]]; then
    mkdir -p "$(dirname "$REPORT")"
    cp "$TMP_REPORT" "$REPORT"
fi

cat "$TMP_REPORT"
exit "$EXIT_CODE"
