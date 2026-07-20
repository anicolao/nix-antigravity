# nix-antigravity

[![CI](https://github.com/anicolao/nix-antigravity/actions/workflows/ci.yml/badge.svg)](https://github.com/anicolao/nix-antigravity/actions/workflows/ci.yml)

Run the official [Google Antigravity CLI](https://antigravity.google/product/antigravity-cli) (`agy`) with Nix on macOS or Linux.

Supported systems:

- Apple Silicon macOS (`aarch64-darwin`)
- Intel macOS (`x86_64-darwin`)
- ARM64 Linux (`aarch64-linux`)
- x86-64 Linux (`x86_64-linux`)

## Run

With [Nix](https://nixos.org/download/) installed and flakes enabled:

```sh
nix run github:anicolao/nix-antigravity
```

Arguments after `--` are passed to `agy`:

```sh
nix run github:anicolao/nix-antigravity -- --version
nix run github:anicolao/nix-antigravity -- --help
```

On first use, Antigravity will guide you through Google authentication. Its configuration and authentication state live in your home directory, so they persist between `nix run` invocations.

To run an exact revision instead of the latest commit, append a commit hash:

```sh
nix run github:anicolao/nix-antigravity/<commit>
```

## Install into a Nix profile

If you want `agy` to remain on your `PATH`:

```sh
nix profile install github:anicolao/nix-antigravity
agy
```

Upgrade it later with:

```sh
nix profile upgrade antigravity-cli
```

## Use from another flake

Add this repository as an input:

```nix
{
  inputs.antigravity.url = "github:anicolao/nix-antigravity";

  outputs = { self, nixpkgs, antigravity, ... }:
    let
      system = "aarch64-darwin";
    in {
      # For example, include this in environment.systemPackages or home.packages.
      packages.${system}.default = antigravity.packages.${system}.default;
    };
}
```

The package is also available as `packages.<system>.antigravity-cli`, and the app as `apps.<system>.antigravity-cli`.

## How it works

The flake downloads the platform-specific archive published by Google, verifies its pinned SHA-512 checksum, installs the binary as `agy`, and patches the dynamic loader paths required on Nix-based Linux systems. It does not run Google's shell installer.

The packaged Antigravity version is **1.1.4**.

## License

The Nix expressions and documentation in this repository are licensed under the [GNU General Public License v3.0](LICENSE).

The downloaded Antigravity CLI binary is third-party software distributed by Google under its own terms. It is not part of this repository and is not relicensed under the GPL.
