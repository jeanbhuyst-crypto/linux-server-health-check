# Linux Server Health Check

A lightweight Bash utility for non-invasive Linux server health diagnostics.

Linux Server Health Check collects essential system information and evaluates
disk usage, available memory, and failed systemd units. It produces a readable
terminal report and supports saving the results to a text file.

**Current version:** 2.0.0

## Features

- Linux kernel and hostname information
- System uptime
- CPU model information
- Root filesystem usage monitoring
- Optional `/mnt/hdd` data filesystem monitoring
- Available RAM monitoring
- Failed systemd unit detection
- Network interface and IP address summary
- Filesystem usage overview
- PASS, WARN, and FAIL health statuses
- Optional text report output
- Exit codes suitable for shell automation

## Requirements

- Linux
- Bash
- Standard Linux command-line utilities
- `systemd` for failed-unit checks
- `ip` command for network interface information

The script also uses common utilities such as `df`, `awk`, `free`,
`mountpoint`, `grep`, `uptime`, and `mktemp`.

No third-party Python packages or external monitoring services are required.

## Quick Start

Clone the version 2.0.0 release:

```bash
git clone --branch v2.0.0 --depth 1 \
  https://github.com/jeanbhuyst-crypto/linux-server-health-check.git

cd linux-server-health-check
```

Make the script executable if necessary:

```bash
chmod +x health-check.sh
```

Run the health check:

```bash
./health-check.sh
```

Save the report to a file:

```bash
./health-check.sh health-report.txt
```

The report path can be relative or absolute, provided the user has permission
to write to its destination.

## Health Check Thresholds

| Check | PASS | WARN | FAIL |
|---|---:|---:|---:|
| Disk usage | Below 80% | 80% to below 95% | 95% or higher |
| Available RAM | 10% or higher | 5% to below 10% | Below 5% |
| Failed systemd units | None detected | Inspection unavailable | One or more detected |

The `/` filesystem is checked on every run.

The `/mnt/hdd` filesystem is checked when that path exists. If it exists but
is not a mount point, the script reports a warning.

Thresholds are currently fixed in the script and are not configurable through
command-line options.

## Example Output

The following is an illustrative example of the health status messages:

```text
[PASS] / disk usage is 28%
[PASS] /mnt/hdd disk usage is 43%
[PASS] Available RAM is 66%
[PASS] No failed systemd services detected

OVERALL STATUS: PASS
Exit code: 0
```

Actual values depend on the system being inspected.

## Exit Codes

| Code | Status | Meaning |
|---:|---|---|
| 0 | PASS | No warning or critical condition detected |
| 1 | WARN | At least one warning was detected |
| 2 | FAIL | At least one critical condition was detected |

These exit codes allow the script to be used in shell automation:

```bash
./health-check.sh
RESULT=$?

case "$RESULT" in
  0) echo "Server health: PASS" ;;
  1) echo "Server health: WARN" ;;
  2) echo "Server health: FAIL" ;;
esac
```

## Safety and Privacy

This tool is designed for non-invasive diagnostics.

- It does not intentionally change system configuration.
- It does not install packages or restart services.
- It does not delete user data.
- It creates a temporary file while generating the report and removes it
  when the script exits.
- If an output path is supplied, it writes the report to that location.
- Root privileges are generally not required for the checks.

Reports may contain hostnames, IP addresses, kernel information, and service
names. Review reports before sharing them publicly or with third parties.

## Scope and Limitations

This project provides basic health indicators. It is not intended to replace:

- A full infrastructure monitoring platform
- Security auditing or vulnerability scanning
- Performance benchmarking
- Automated incident response or remediation
- Remote monitoring and alerting

A PASS result means that the checks implemented by this script did not detect
a warning or critical condition. It does not guarantee that the server is
secure, fully operational, or free of faults.

## Project Status

Version 2.0.0 is a portfolio demonstration release.

The project has been tested with normal and simulated PASS, WARN, and FAIL
conditions. It has not been represented as independently audited or
production-validated customer work.

## License

No open-source license has been added yet. All rights remain with the
copyright holder unless a license is subsequently published.
