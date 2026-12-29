# ROS 2 Lyrical workspace

Run commands from `/app` in the [development container](../../README.md) or from `workspaces/openpi_ws` on native Linux x86-64.

## Install and activate

Docker mounts the repository's `packages/` as `src/`. Interactive Bash sources `/usr/local/bin/pixi_dev_init.sh` (copied from `.config/dev/init_pixi.bash`) via `~/.bashrc`. This script runs `pixi install` and activates the default environment automatically. Use `pixi install --locked` to check that the committed resolution matches the manifest.

For native development, use Pixi 0.85.0 in a separate checkout so the host and container have independent environment and build paths. From the workspace root on a fresh clone, run:

```bash
ln -s ../../packages src
pixi global install pixi-ros==0.7.0
pixi install --locked
pixi shell
```

Ensure Pixi's global bin directory is on your PATH. Compose sets `RMW_IMPLEMENTATION=rmw_cyclonedds_cpp` and `ROS_DOMAIN_ID=0`. Export those variables yourself to match Docker on the host. Pixi leaves runtime settings alone.

## Manage ROS packages

`pixi.toml` defines the channels, platform, ROS distribution, tools, activation script and tasks. The `pixi-build` preview enables native local package registration under `[dev]`. Each package's `package.xml` declares its ROS dependencies. `pixi.lock` records the resolved versions for reproducible installs. Commit manifest and lockfile changes alongside the relevant package changes.

### Register a new package

Place the package with its `package.xml` under `src/`. From the workspace root, run:

```bash
pixi-ros init --distro lyrical --platform linux-64 --dev
pixi install
```

Review the generated `[dev]` entry and the lockfile diff. For example, a package named `my_robot` in `src/my_robot` registers as `ros-lyrical-my-robot = { path = "src/my_robot/package.xml" }`.

### Change dependencies of a registered package

Edit its `package.xml`, then run `pixi install` to resolve the changes and refresh the lockfile. Existing registrations do not need another init. Verify with `pixi install --locked` and rebuild.

### Remove or move a package

Remove the corresponding `[dev]` entry when deleting a package. For a move, update its registered path to the new location under `src/`. Adjust references in dependent packages, run `pixi install`, then clean and rebuild to clear stale overlay paths.

## Build and test

```bash
pixi run build
source install/setup.bash
pixi run test
pixi run test-result
pixi run clean
```

Builds use symlink installation and restrict CMake's Python discovery to the active environment. Build and test scan `src/`. Pixi sources `install/setup.bash` on activation when present. Source it after a build to update the current shell. Cleaning deletes `build/`, `install/` and `log/`. Start a fresh shell after cleaning to discard previously exported paths.

Docker loads these Bash shortcuts automatically. Native Bash users can run `source .config/dev/.bash_aliases`.

| Shortcut | Action |
| --- | --- |
| `cb`, `cbs` | Build and source the overlay |
| `cbps NAME...` | Build selected packages |
| `cbps_gdb NAME...` | Build selected packages with RelWithDebInfo |
| `s` | Source the overlay after a selective build |
| `ct`, `ctps NAME...` | Test all or selected packages |
| `ct_cohesion`, `ctps_cohesion NAME...` | Group test output by package |
| `cclean` | Clean workspace artifacts |
