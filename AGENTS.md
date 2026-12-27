# Conventions

- `hosts/` holds machine-specific settings; anything shared goes in `modules/` or `home/`
- Modules are self-contained and don't depend on each other
- Comments explain why, never what
- Format with `nix fmt` and check with `nh os build`
- Conventional commits
