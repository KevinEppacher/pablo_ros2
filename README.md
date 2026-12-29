# pablo_ros2

ROS 2 Lyrical development workspace for Linux x86-64. Pixi installs RoboStack and the build tools. Docker Compose sets CycloneDDS and ROS domain ID 0.

## Repository layout

- `packages/` holds shared ROS package sources, mounted at `/app/src`.
- `workspaces/openpi_ws/` is the workspace root, mounted at `/app`. It contains the Pixi manifest, lockfile and development configuration under `.config/dev/`.
- `docker/dev/compose.yaml` defines the interactive development container.

## Start development

Run these commands from the repository root with Docker and the Compose plugin installed. The container uses host networking, privileged device access and the host X11 socket. Use a trusted development host.

```bash
docker compose -f docker/dev/compose.yaml build
docker compose -f docker/dev/compose.yaml up -d
docker compose -f docker/dev/compose.yaml exec openpi_container bash
```

Interactive Bash runs as `ubuntu` (UID 1000 by default), installs or validates dependencies and activates Pixi. Allow time for downloads on first startup. In `/app`, run:

```bash
pixi install --locked
pixi run build
source install/setup.bash
pixi run test
pixi run test-result
pixi run clean
```

See the [workspace guide](workspaces/openpi_ws/README_PIXI.md) for native setup, package registration, dependency changes and shell shortcuts.

Exit the shell and stop the container from the repository root with `docker compose -f docker/dev/compose.yaml down`.
