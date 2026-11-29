# Repository Agent Guide

## Essential Commands

### Formatting (ALWAYS run before a commit)

```
nix fmt .               # Format all Nix files with alejandra
nix fmt . -- --check    # Check formatting without modifying files
```

### Linting

```
nix build .#checks.x86_64-linux.statix --no-link   # Alternative via build

```

## Code Style Guidelines

### Nix Formatting
- Use `alejandra` for all Nix files (automated via `nix fmt`)
- Maximum line length: 80 characters
- 2-space indentation (alejandra default)

### Module Structure
```nix
# Standard module pattern
{ config, lib, pkgs, ... }: {
  options = {
    # Module options here
  };

  config = {
    # Configuration here
  };
}
```

### Import and Attribute Conventions
```nix
# Input imports (first line)
{ config, lib, pkgs, ... }:

# Option definitions use lib.mkOption
options.myOption = lib.mkOption {
  type = lib.types.str;
  default = "default";
  description = "Description of the option";
};

# Conditional config
config = lib.mkIf condition {
  # Configuration
};
```

### Type Definitions
- Always specify types with `lib.mkOption`
- Use specific types (`lib.types.str`, `lib.types.listOf lib.types.str`)
- Provide descriptions for all options
- Use `lib.mkDefault` for sensible defaults

### Error Handling
- Use `lib.mkIf` for conditional configuration
- Validate inputs with proper types
- Use `lib.asserts.assertMsg` for runtime assertions when needed

### Import Organization
```nix
# 1. Standard inputs
{ config, lib, pkgs, inputs', ... }:

# 2. Local imports
let
  myHelper = import ../helpers.nix { inherit lib; };
in

# 3. Module body
{
  # Configuration
}
```

## File Organization Patterns

### Module Exports
Modules should be exported in `default.nix` files:
```nix
{
  nobbz.homeManagerModules = {
    "myProgram" = ./my-program;
    "myService" = ./my-service;
  };
}
```

### Package Definitions
```nix
{ pkgs, ... }:
{
  advcp = pkgs.callPackage ./advcp { };
  myPackage = pkgs.callPackage ./my-package { };
}
```

