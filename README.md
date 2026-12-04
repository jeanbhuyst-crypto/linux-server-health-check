# Linux Server Health Check

A read-only Bash utility for basic Linux server health monitoring.

## Features

- Operating system and kernel information
- Uptime and CPU information
- Root and data disk usage checks
- Available memory checks
- Failed systemd service detection
- Network interface information
- PASS, WARN and FAIL health statuses
- Text report output
- Exit codes for automation

## Requirements

- Linux
- Bash
- Standard Linux command-line utilities
- systemd for service checks

## Usage

Run diagnostics:

    ./health-check.sh

Save a report:

    ./health-check.sh health-report.txt

## Default thresholds

- Disk warning: 80%
- Disk critical: 95%
- Available memory warning: below 10%
- Available memory critical: below 5%

## Exit codes

- 0: PASS
- 1: WARN
- 2: FAIL

## Safety

Read-only diagnostic operations.
Does not intentionally modify system configuration,
restart services, install packages, or delete user data.

## Project status

Portfolio demonstration project.
Not yet represented as production-tested customer work.
