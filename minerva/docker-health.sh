#!/bin/bash

# =============================================================================
# docker-health.sh — Minerva Docker Health Reporter
# Displays a formatted overview of all Docker containers including name,
# stack, status, and uptime. Also shows per-container CPU, memory, and
# network I/O usage, plus host-level memory and CPU load.
#
# Requirements: Docker, run as a user with Docker access
# =============================================================================

BOLD="\e[1m"
CYAN="\e[36m"
GREEN="\e[92m"
RED="\e[31m"
DIM="\e[2m"
RESET="\e[0m"

section() {
    echo ""
    echo -e "${BOLD}${CYAN}══════════════════════════════════════════════════════════════${RESET}"
    echo -e "${BOLD}${CYAN}  $1${RESET}"
    echo -e "${BOLD}${CYAN}══════════════════════════════════════════════════════════════${RESET}"
}

# =============================================================================
# SECTION 1 — CONTAINER OVERVIEW
# =============================================================================
section "CONTAINER OVERVIEW"

# Header row
printf "\n  ${BOLD}%-22s %-20s %-12s %-30s${RESET}\n" \
    "CONTAINER" "STACK" "STATUS" "UPTIME"
printf "  ${DIM}%-22s %-20s %-12s %-30s${RESET}\n" \
    "──────────────────────" "────────────────────" "────────────" "──────────────────────────────"

# Loop through all containers and display name, stack, status, and uptime
docker ps -a --format "{{.Names}}" | while read -r NAME; do

    STATUS=$(docker inspect --format "{{.State.Status}}" "$NAME" 2>/dev/null)

    # Calculate uptime for running containers
    if [ "$STATUS" = "running" ]; then
        STARTED=$(docker inspect --format "{{.State.StartedAt}}" "$NAME")
        START_EPOCH=$(date -d "$STARTED" +%s 2>/dev/null)
        NOW_EPOCH=$(date +%s)
        ELAPSED=$(( NOW_EPOCH - START_EPOCH ))
        DAYS=$(( ELAPSED / 86400 ))
        HOURS=$(( (ELAPSED % 86400) / 3600 ))
        MINS=$(( (ELAPSED % 3600) / 60 ))
        UPTIME="${DAYS}d ${HOURS}h ${MINS}m"
        STATUS_LABEL="${GREEN}${STATUS}${RESET}"
    else
        UPTIME="—"
        STATUS_LABEL="${RED}${STATUS}${RESET}"
    fi

    # Stack name sourced from the com.docker.compose.project label
    STACK=$(docker inspect --format \
        '{{index .Config.Labels "com.docker.compose.project"}}' "$NAME" 2>/dev/null)
    [ -z "$STACK" ] && STACK="${DIM}(none)${RESET}"

    printf "  %-22s %-20b %-22b %-30s\n" \
        "$NAME" "$STACK" "$STATUS_LABEL" "$UPTIME"

done

# =============================================================================
# SECTION 2 — RESOURCE USAGE
# =============================================================================
section "RESOURCE USAGE"

# Pull host-level memory and CPU stats for context
TOTAL_MEM_KB=$(grep MemTotal /proc/meminfo | awk '{print $2}')
AVAIL_MEM_KB=$(grep MemAvailable /proc/meminfo | awk '{print $2}')
TOTAL_MEM_GB=$(awk "BEGIN {printf \"%.1f\", $TOTAL_MEM_KB/1024/1024}")
AVAIL_MEM_GB=$(awk "BEGIN {printf \"%.1f\", $AVAIL_MEM_KB/1024/1024}")
USED_MEM_GB=$(awk "BEGIN {printf \"%.1f\", ($TOTAL_MEM_KB-$AVAIL_MEM_KB)/1024/1024}")
CPU_COUNT=$(nproc)
CPU_LOAD=$(cut -d' ' -f1 /proc/loadavg)

echo ""
echo -e "  ${BOLD}Host Resources:${RESET}"
printf "  %-16s %s / %s GB used  (%s GB available)\n" \
    "Memory:" "$USED_MEM_GB" "$TOTAL_MEM_GB" "$AVAIL_MEM_GB"
printf "  %-16s %s  (%s logical CPUs)\n" \
    "CPU Load (1m):" "$CPU_LOAD" "$CPU_COUNT"

echo ""

# Header row for per-container stats
printf "  ${BOLD}%-22s %10s %28s %20s${RESET}\n" \
    "CONTAINER" "CPU %" "MEMORY" "NET I/O"
printf "  ${DIM}%-22s %10s %28s %20s${RESET}\n" \
    "──────────────────────" "──────────" "────────────────────────────" "────────────────────"

docker stats --no-stream --format \
    "{{.Name}}|{{.CPUPerc}}|{{.MemUsage}}|{{.MemPerc}}|{{.NetIO}}" \
| while IFS='|' read -r NAME CPU MEM MEMP NET; do
    printf "  %-22s %10s %20s (%5s) %20s\n" \
        "$NAME" "$CPU" "$MEM" "$MEMP" "$NET"
done

# =============================================================================
# Footer
# =============================================================================
echo ""
echo -e "${BOLD}${CYAN}══════════════════════════════════════════════════════════════${RESET}"
echo -e "  $(date '+%Y-%m-%d %H:%M:%S %Z')  |  Host: $(hostname)"
echo -e "${BOLD}${CYAN}══════════════════════════════════════════════════════════════${RESET}"
echo ""