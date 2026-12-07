<div align="center">
    <h1>aether</h1>
</div>

This is a collection of Nix configurations for my devices. It has seen many revisions over the ~1.5y that I've used Nix and NixOS for, but can be considered mature now.

## Foreword
Some parts of this repository are inspired by or adapted from other people's configs and Nix infrastructure. Check out the <a href="#credits">credits section</a> below for a list of awesome individuals I have borrowed code for this repo from in the past!

And if anything here seems useful to you, feel free to use it for your own projects! (If possible, please try to credit me too though)

## Overview
> [!CAUTION]
> Make sure that you know what you're doing when taking something from this config,
> just because it works here doesn't have to mean it'll also work in your case!

This repository uses [flakes](https://wiki.nixos.org/wiki/Flakes) as a base, but inputs are managed with [tack](https://github.com/manic-systems/tack). The reason for this is that tack allows for much more versatility and generally has a much nicer interface than flakes do.

One of the goals that this project is trying to achieve, is to balance performance with usability, so usage of libraries which make use of [lib.evalModules](https://nixos.org/manual/nixpkgs/unstable/#module-system-lib-evalModules) or similarly performance-heavy features are kept to a minimum. In practise, this means that comparatively low rebuild times of ~9s[^1] are possible.

Furthermore, this repo uses the [adios](https://github.com/llakala/lladios) module system and [adios-wrappers](https://github.com/llakala/adios-wrappers) as a way to comfortably share modules between potentially incompatible devices. An adios module can, if properly made, work across NixOS, macOS, other Linux distributions and more.

### Structure
- `.tack` Tack directory containing the custom resolver and `pins.toml`, which is where inputs are declared
- `.tangled` Basic CI for mirroring to github and running a flake check
- `assets/` Things like wallpapers or colour palettes
- `hosts/` Host-specific configuration for my devices
- `lib/` Custom library functions which are used across my configs
- `modules/` Collection of modules, generally device-agnostic
    - `macOS/` Mac specific modules
    - `spicetify/` Minimal spicetify configuration
    - `wrappers/` Adios wrappers; my preferred way to configure a program
- `flake.nix` Entrypoint

### Hosts
These are the machines defined in my flake. Some of them may not be used anymore, and are marked as such

#### juno
The configuration I use on my main workstation. I use it for pretty much anything ranging from programming to art.

It uses the [mango](https://github.com/mangowm/mango) wayland compositor and a custom Astal shell I made called [nightingale](https://tangled.org/did:plc:gystghzur7blqohuy6irlehs).

#### callisto
A general purpose server for pretty much everything I selfhost, including [my website](https://itsyunaya.app), some game servers, storage, a nix builder setup and much more.

#### ashleys-macbook-pro
My macbook that I mainly use for Uni or when I'm not home. Has [nix-darwin](https://github.com/nix-darwin/nix-darwin) for additional modules, but is otherwise mainly reliant on my adios wrappers.

#### ceres
Raspberry Pi with nixOS running pi-hole. Rebuilds extremely slowly so I don't use it for anything else.

### Notable software
- Any programming and writing I do is done via [neovim](https://neovim.io) and my [custom config](https://tangled.org/did:plc:43ip25mi4lvrgc543kqprzfe)
- Much of the Nix infrastructure I use is made by [manic systems](https://manic.systems), this includes things like [circus](https://github.com/manic-systems/circus) for my CI, [ncro](https://github.com/manic-systems/ncro) for my cache routing or [tack](https://github.com/manic-systems/tack) for my input pinning
- My music player of choice is [rmpc](https://rmpc.mierak.dev/), a tui client for mpd

## Credits
A list of awesome people I have taken inspiration from!

- [llakala/nixos](https://github.com/llakala/nixos/) — Adios wrappers, recursive import function and Neovim
- [poz/niksos](https://nix.poz.pet) — The idea for this credits section
- [NotAShelf/nyx](https://github.com/NotAShelf/nyx) — (Parts of the) config and readme structure
- [PartlyAwesome/nixos](https://github.com/PartlyAwesome/nixos) — Audio setup
- [ptr.pet/ark](https://tangled.org/ptr.pet/ark) — Sections of the Nushell config

[^1]: Measured on host `juno` with AMD Ryzen 9 5900X CPU

