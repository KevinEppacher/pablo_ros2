#!/usr/bin/env bash
set -euo pipefail

GREEN='\033[0;32m'
CYAN='\033[0;36m'
BOLD='\033[1m'
RESET='\033[0m'

pixi install --locked
pixi run build

available=$(pixi run colcon list --base-paths src --names-only)
log_file=$(mktemp)
trap 'rm -f "$log_file"' EXIT

run_colcon_tests() {
    local package="$1"
    if ! grep -Fxq "$package" <<< "$available"; then
        echo "Missing CI package: $package" >&2
        return 1
    fi

    if pixi run test --packages-select "$package" --event-handlers console_direct+ >"$log_file" 2>&1; then
        printf '\033[32m✓ %s\033[0m\n' "$package"
    else
        cat "$log_file" >&2
        pixi run test-result --test-result-base "build/$package"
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
