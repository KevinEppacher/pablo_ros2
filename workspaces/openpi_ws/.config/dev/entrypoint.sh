#!/bin/bash

# Initialize and activate the Pixi environment
if [[ "${CONDA_PREFIX:-}" != "/app/.pixi/envs/default" ]]; then
    if pixi install --manifest-path /app/pixi.toml; then
        eval "$(pixi shell-hook --manifest-path /app/pixi.toml --shell bash)"
    else
        echo "[PABLO] Failed to initialize the Pixi environment." >&2
        return 1
    fi
fi

# Display the active Pixi environment in the shell prompt
if [[ -n "${PIXI_PROMPT:-}" && "$PS1" != *"$PIXI_PROMPT"* ]]; then
    PS1="${PIXI_PROMPT}${PS1}"
fi
