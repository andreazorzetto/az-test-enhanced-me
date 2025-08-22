# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

Docker container that extends `andreazorzetto/az-basic:2022.4.818.13` with:
- Custom entrypoint that copies `.aquasec` folder from container filesystem
- Health check service on port 8080 that reports copy completion status

## Development Commands

### Build Docker Image
```bash
docker build -t enhanced-aquasec .
```

### Run Container
```bash
# With default target directory (/mnt/aquasec)
docker run -p 8080:8080 enhanced-aquasec

# With custom target directory
docker run -p 8080:8080 -e AQUASEC_TARGET_ME=/custom/path enhanced-aquasec

# With volume mount to persist copied data
docker run -p 8080:8080 -v /host/path:/mnt/aquasec enhanced-aquasec
```

### Check Health Status
```bash
curl http://localhost:8080/health
```

## Architecture

- **Dockerfile**: Extends base image, installs Python3 for health server, sets up entrypoint
- **entrypoint.sh**: Bash script that:
  - Copies `.aquasec` folder to `$AQUASEC_TARGET_ME` (default: `/mnt/aquasec`)
  - Runs Python HTTP server on port 8080 for health checks
  - Returns HTTP 200 after copy completes, HTTP 503 while in progress

## Environment Variables

- `AQUASEC_TARGET_ME`: Target directory for copying .aquasec folder (default: `/mnt/aquasec`)