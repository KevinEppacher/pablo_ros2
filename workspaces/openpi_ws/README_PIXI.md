# ROS 2 Lyrical workspace

Run commands from `/app` in the [development container](../../README.md) or from `workspaces/openpi_ws` on native Linux x86-64.

## Install and activate

Docker mounts the repository's `packages/` as `src/`. Interactive Bash sources `/usr/local/bin/pixi_dev_init.sh` (copied from `.config/dev/scripts/bash/init_pixi.bash`) via `~/.bashrc`. This script runs `pixi install` and activates the default environment automatically. Use `pixi install --locked` to check that the committed resolution matches the manifest.

For native development, use Pixi 0.85.0 in a separate checkout so the host and container have independent environment and build paths. From the workspace root on a fresh clone, run:

```bash
test -e src || ln -s ../../packages src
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
pixi run test
pixi run test-result
```

To select packages, append standard Colcon arguments. Each command runs all registered tests for the selected packages.

```bash
pixi run test --packages-select test_ament_cmake
pixi run test --packages-select test_ament_python
pixi run test --packages-select test_ament_cmake test_ament_python
```

Builds use symlink installation and restrict CMake's Python discovery to the active environment. Build and test scan `src/`. Pixi sources `install/setup.bash` on activation when present. Source it after a build to update the current shell. `pixi run clean` deletes `build/`, `install/` and `log/`. Start a fresh shell after cleaning to discard previously exported paths.

Docker loads these Bash shortcuts automatically. Native Bash users can run `source .config/dev/scripts/bash/.bash_aliases`.

| Shortcut | Action |
| --- | --- |
| `cb`, `cbs` | Build and source the overlay |
| `cbps NAME...` | Build selected packages |
| `s` | Source the overlay after a selective build |
| `ct`, `ctps NAME...` | Test all or selected packages |
| `ct_cohesion`, `ctps_cohesion NAME...` | Group test output by package |
| `cclean` | Clean workspace artifacts |

## Package tests

Declare test dependencies in each package's `package.xml`. For these Lyrical packages, Pixi resolves the `test_depend` entries through the local `[dev]` registrations, including both mypy integrations and Pytest. No additional workspace test dependencies are needed. Resolution requires an available ROS package or Conda mapping in the configured channels.

- In `test_ament_cmake`, `BUILD_TESTING` enables `ament_lint_auto_find_test_dependencies()` with `ament_lint_common`, `ament_add_gtest()` and `ament_add_pytest_test()`. The automatic mypy hook takes no configuration, so the package excludes that hook and calls `ament_mypy(CONFIG_FILE ...)` once. The Cppcheck test opts into running 2.x, which Ament otherwise skips for performance. Uncrustify uses four spaces.
- In `test_ament_python`, Pytest discovers the unit test and Ament lint tests in `test/`. The mypy test calls `ament_mypy.main.main(argv=['--config', 'mypy.toml'])` from the package root. Both packages check source, tests and launch files with Python 3.14 settings. Only the Python package allows missing setuptools stubs for `setup.py`.

`pixi run test` returns nonzero on failures. Run `pixi run test-result` even after a failure. It reads stored reports, including earlier results for unselected packages. Clean and rebuild for a fresh report. Manifest validation needs network access to the ROS schema. Ament xmllint 0.20.6 reports only the last XML file per invocation. Each example currently has just `package.xml`.

## Continuous integration

Run the complete CI procedure from the workspace root.

```bash
bash .config/ci/scripts/bash/run_unit_tests.bash
```

The script installs locked dependencies, builds every package in `src/`, tests the packages listed after `--packages-select`, and reports results even when tests fail. Run `pixi run clean` first to discard previous reports. Use `pixi run test` independently to test the entire workspace.

Each workspace owns the packages explicitly selected in its CI script. Build shared packages in every relevant workspace to verify compatibility, and select each for regular testing in just one script.

To add a workspace, add its script and a separate job in [ci.yaml](../../.github/workflows/ci.yaml) with its own working directory, manifest path, report paths and artifact name. Download OpenPI XML reports from **Actions → workflow run → Artifacts → openpi-test-reports**, including after test failures.
