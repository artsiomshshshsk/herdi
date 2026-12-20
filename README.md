# Herdi

**Herdi** is an Apache-2.0 fork of [`herdrdev/herdr-app`](https://github.com/herdrdev/herdr-app) paired with **[`herdi-core`](https://github.com/artsiomshshshsk/herdi-core)** (fork of [`herdrdev/herdr-core`](https://github.com/herdrdev/herdr-core)) for macOS and Linux with **100% of telemetry, background auto-updaters, media pings, and cloud/P2P relays compiled out**.

## What is compiled out vs upstream

1. **Zero usage telemetry (`src/telemetry.rs`):** `telemetry.herdr.dev/v1/report` and local `~/.config/*/telemetry/` tracking are completely removed at compile time.
2. **Zero feedback/screenshot upload (`src/feedback.rs`):** `telemetry.herdr.dev/v1/feedback` is compiled out.
3. **Zero background auto-update & media fetches (`src/update.rs`, `src/update_notes.rs`, `scripts/package`):** Hourly polling to `releases.herdr.dev` and startup downloads from `media.herdr.dev` are disabled at compile time.
4. **Zero P2P QUIC / Cloud relays (`herdi-core`):** `iroh` P2P NAT-traversal, `cloud.herdr.dev`, and `relay-*.herdr.dev` are physically removed from `herdi-core/Cargo.toml` and source; remote connections use direct OpenSSH only.
5. **Isolated identity & paths:** Installs as `~/Applications/Herdi.app` (`dev.herdi.app`), CLI `~/.local/bin/herdi` + `~/.local/bin/herdi-core` (`hdi`), config `~/.config/herdi` & `~/.config/herdi-core`, and daemon `Herdi Core.app` (`dev.herdi.core`).

## Install on macOS / Linux (from GitHub Releases)

```sh
curl -fsSL https://raw.githubusercontent.com/artsiomshshshsk/herdi/master/distribution/install.sh | sh
```

This downloads the latest prebuilt `Herdi.app` from GitHub Releases into `~/Applications/Herdi.app`, links `~/.local/bin/herdi`, and installs `herdi-core` (`Herdi Core.app` + `~/.local/bin/hdi`) from [`artsiomshshshsk/herdi-core`](https://github.com/artsiomshshshsk/herdi-core) if not present yet. Re-run the same command any time to update from a new GitHub Release.

## Build from source

Requires Rust `1.95.0`, Zig `0.16.0`, and `just`:

```sh
git clone --recurse-submodules https://github.com/artsiomshshshsk/herdi.git
cd herdi
just install
```

## Attribution & License

Licensed under the [Apache License 2.0](LICENSE). Forked from [`herdrdev/herdr-app`](https://github.com/herdrdev/herdr-app); all upstream copyright notices and [`THIRD-PARTY-NOTICES`](THIRD-PARTY-NOTICES) are preserved.
