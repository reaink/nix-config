# Custom Overlays

This directory contains custom Nix overlays for packages that need special handling or newer versions than the locked nixpkgs provides.

## Other overlays

- `vercel-cli.nix` — packages the `vercel` CLI (darwin only).
- `fix-openldap-tests.nix`, `fix-libkgapi-gcc15-ice.nix`, `onlyoffice-cjk-fonts.nix` — NixOS-side build fixes / tweaks.
