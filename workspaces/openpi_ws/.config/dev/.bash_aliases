# Run from the workspace root. Source overlays in the calling shell.
# Dependency management
alias pdi='pixi-ros init --distro lyrical --platform linux-64 --dev && pixi install'
# Workspace management
alias cclean='pixi run clean'
alias s='source install/setup.bash'
# Build
alias cb='pixi run build && source install/setup.bash'
alias cbs='cb'
# Append the debug flag to the build task's --cmake-args list.
alias cbps='pixi run build --packages-select'
alias cbps_gdb='pixi run build -DCMAKE_BUILD_TYPE=RelWithDebInfo --packages-select'
# Test
alias ct='pixi run test'
alias ctps='pixi run test --packages-select'
alias ctps_cohesion='pixi run test --event-handlers console_cohesion+ --packages-select'
alias ct_cohesion='pixi run test --event-handlers console_cohesion+'
