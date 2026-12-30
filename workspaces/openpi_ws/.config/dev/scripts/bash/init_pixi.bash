#!/bin/bash

# Sourced by interactive Bash, including shells that inherit an active environment.
if ! pixi install --manifest-path /app/pixi.toml; then
    echo "[pixi-dev] Dependency installation failed. Check the errors above and retry 'pixi install' in /app." >&2
    return 1
fi

if [[ ${CONDA_PREFIX:-} != /app/.pixi/envs/default || ${PIXI_PROJECT_ROOT:-} != /app ]]; then
    if ! activation_script=$(pixi shell-hook --manifest-path /app/pixi.toml --shell bash) || [[ -z $activation_script ]]; then
        unset activation_script
        echo "[pixi-dev] Cannot generate activation script. Run 'pixi shell-hook --shell bash' in /app for details." >&2
        return 1
    fi
    if ! eval "$activation_script"; then
        unset activation_script
        echo "[pixi-dev] Activation failed. Check the workspace activation script and reopen Bash." >&2
        return 1
    fi
    unset activation_script
fi

if [[ -n ${PIXI_PROMPT:-} && ${PS1:-} != *"$PIXI_PROMPT"* ]]; then
    PS1="${PIXI_PROMPT}${PS1:-}"
fi
