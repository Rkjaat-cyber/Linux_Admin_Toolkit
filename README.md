# Linux System Administration & Automation Toolkit

**Course:** SECSE002 - Linux System & Shell Scripting Lab  
**Program:** MCA Semester I  
**Academic Year:** 2026-27

## Project Overview

A menu-driven Bash toolkit that automates Linux system administration tasks: backup/restore, system monitoring, log analysis, process/service/disk analysis, and automated maintenance.

## Prerequisites

- Ubuntu/Linux terminal (WSL2 supported)
- Bash 4.0+
- Standard utilities: `tar`, `gzip`, `ps`, `free`, `df`, `du`, `grep`, `awk`, `sed`, `find`, `sort`, `date`
- Git (for version control)

Install missing tools:
```bash
sudo apt update
sudo apt install -y tar gzip procps grep sed gawk findutils coreutils git
