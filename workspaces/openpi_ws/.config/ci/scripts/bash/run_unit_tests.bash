#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

echo -e "${BOLD}${CYAN}Installing workspace dependencies...${RESET}"
pixi install --locked

echo
echo -e "${BOLD}${CYAN}Building workspace...${RESET}"
pixi run build

echo
echo -e "${BOLD}${CYAN}Running package tests...${RESET}"

run_colcon_tests() {
    local package="$1"
    local log_file

    log_file="$(mktemp)"

    if pixi run test \
        --event-handlers console_direct+ \
        --packages-select "$package" \
        >"$log_file" 2>&1
    then
        echo -e "${GREEN}✓ ${package}${RESET}"
        rm -f "$log_file"
    else
        echo -e "${BOLD}${RED}✗ ${package} failed${RESET}"
        echo
        cat "$log_file"
        rm -f "$log_file"
        return 1
    fi
}

run_colcon_tests pablo_core
run_colcon_tests test_ament_cmake
run_colcon_tests test_ament_python

echo
echo -e "${BOLD}${CYAN}Test results...${RESET}"
pixi run test-result

echo
echo -e "${BOLD}${GREEN}✓ All CI checks passed${RESET}"
