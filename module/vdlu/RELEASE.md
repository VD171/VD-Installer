<!--
  ======================================================================
   VD INSTALLER  ::  frictionless root sideload installer
   Install sideload APKs as root (single/batch/split), no friction: KernelSU/APatch/Magisk WebUI.

   Copyright (C) 2026  VD171
   SPDX-License-Identifier: AGPL-3.0-or-later

   Free software under the GNU AGPL v3 or later. NETWORK COPYLEFT: run a
   modified version, even as a service, and you MUST offer its source.

   Site           : https://vd171.ru
   Site           : https://vd.priv8.ru
   Site           : https://vd171.github.io/VD-Modules/
   Source         : https://github.com/VD171/VD-Installer
   GitHub         : @VD171 https://github.com/VD171
   XDA-Developers : @VD171 https://xdaforums.com/m/vd171.4699873/
   XDA thread     : https://xdaforums.com/t/VD-Installer.4809504/
   Telegram       : @VD_Priv8 https://t.me/VD_Priv8
   Channel        : @Priv8_VD https://t.me/Priv8_VD
   Discord        : @VD.Priv8 https://discord.com/users/1296831918989639721
   E-mail         : vd.priv8@pm.me
  ======================================================================
-->

# VDLU release step - VD-Installer

VD-Installer carries the vendored [VDLiveUpdate](https://github.com/VD171/VDLiveUpdate) (VDLU) engine (`module/vdlu/`, profile `hardened`). Besides the usual
flashable `.zip` assets, each release also publishes a content-addressed feed (`manifest.json` + `blobs/`)
so installed devices update **flashlessly and incrementally** - fetching only the files that changed,
applying the live ones without a reboot. The `.zip` stays the first-install and fallback path; VDLU is
additive and never replaces it.

**Why this also matters: cheap, live updates.** A static zip update (`update.json` for the root manager,
the MMRL feed) can only point at ONE `zipUrl`, and the device sends no ABI in the request, so it always
serves the universal zip (all four ABIs; `customize.sh` prunes to the device ABI on flash). VDInstaller is
small - one universal zip of a few MB, comfortably under MMRL's 50 MB cap - so there is no heavy flavor to
lose, but a full re-download every release is still wasteful. VDLU sidesteps that: it diffs the
**installed** tree against the feed and fetches only the files that changed, so an unchanged `jq` / `abx` /
engine is never refetched and the update applies live, no reboot. So "keep updates cheap and live" is,
concretely, "keep the VDLU feed live"; the universal zip remains first-install and fallback only.

The feed is produced by the canonical tools in `VD/Sources/VDLiveUpdate/producer/` and consumed by the
vendored engine here. The private signing key stays with the release operator, never in the repo or on a
device (`VDLiveUpdate/keys/vd-2026.pem`, gitignored); only the public key is embarked, as the RAW
32-byte `vd-2026.pub` in `module/vdlu/keyring/`. On-device signature verification uses the embedded
`ed25519-mini` (per-ABI under `module/vdlu/verify/`, pruned to the device ABI by `customize.sh`), not
openssl; blobs are gzip (`enc:"gz"`) and the manifest is `engine_min:3`. Contract:
`VDLiveUpdate/INTERFACES.md` §3/§6; architecture:
`MODULO_VDLU.md` §12/§13 (the VDLU design doc).

## Prerequisites

- `python3` and `openssl` (3.x) on the build host (the producer tools, not the device).
- The private key `VD/Sources/VDLiveUpdate/keys/vd-2026.pem`. Its public half is already embarked at
  `module/vdlu/keyring/vd-2026.pub` and its `key_id` is `vd-2026`.
- The final module tree the `.zip` ships - the same tree assembled in CI after the binaries are built and
  `README.md`/`LICENSE` are staged (`.github/workflows/VD-Installer.yml`), i.e. `module/` post-packaging. The
  feed must be packed from that exact tree so every published blob reverifies against what users flash.

## Steps (per release, after the `.zip` assets are built)

```sh
VDLU=../VDLiveUpdate                 # VD/Sources/VDLiveUpdate
OUT=./vdlu-feed                      # manifest.json + blobs/ land here
VER=10100                            # module.prop versionCode (monotonic; hardened blocks downgrade)
NAME=v1.01                           # module.prop versionName

# 0. stage the SHIPPED tree. The CI zips module/ with `-x 'bin/*/.gitkeep'`, so the feed must be
#    packed from a copy with those placeholders stripped: otherwise the manifest lists the
#    `bin/<abi>/.gitkeep` files the installed module does NOT have, and the engine sees a phantom
#    diff on them. (Verified locally: pack of module/ lists 4 `.gitkeep`; pack of the stripped tree
#    lists 0.) The CI also drops the dev-only vdlu/RELEASE.md from shipped trees (seed_baseline does),
#    so strip both here too, or the feed lists a RELEASE.md the installed tree does not have; everything
#    else in module/ ships.
rm -rf _shipped && cp -a module _shipped && rm -f _shipped/bin/*/.gitkeep _shipped/vdlu/RELEASE.md
TREE=_shipped                        # == exactly what every device flashes

# 1. pack the tree into a content-addressed feed (dedup; --prev computes delete[]).
#    Blobs are gzip (enc:"gz"); the manifest carries engine_min:3 (the slim engine).
"$VDLU/producer/vdlu-pack" "$TREE" "$OUT" vdinstaller "$VER" --version-name "$NAME" --channel stable \
    [--prev ./prev-feed/manifest.json]

# 2. sign the manifest in place (ed25519; key_id must match the embarked pubkey).
"$VDLU/producer/vdlu-sign" "$OUT/manifest.json" "$VDLU/keys/vd-2026.pem" vd-2026

# The install "from:0" seed (vdlu/baseline.json) is NOT produced here. The github CI already stamps a
# keyless, per-variant baseline into every .zip (.github/workflows/VD-Installer.yml -> seed_baseline),
# so a fresh install is born "current" without the private key ever touching CI. Nothing to copy.
```

> **Baseline is automatic and keyless - no open decision.** Each `.zip` already ships `vdlu/baseline.json`,
> the content-addressed manifest of exactly what the universal zip installs, stamped by the CI with the
> vendored keyless `vdlu-pack`
> (`.github/scripts/vdlu-pack` - hash + gzip only, never signs). The engine seeds its local `current.json`
> from it: it is trusted install-local state (it rode in the flashed zip), not a fetched blob, so it is
> never signature-verified - only the FETCHED feed manifest is (`vdlu-verify`). So the private key stays
> entirely off the CI and signs only the feed above. `baseline.json` is per-release and gitignored; the CI
> regenerates it every build, matching each variant's installed tree, so the first self-update per install
> is an incremental diff instead of a from:0 full re-fetch.

- `module` is `id=vdinstaller`, so the `vdlu-pack` module id is `vdinstaller`; the feed is published under the
  `source` the config seeds (`https://vd171.github.io/VD-Modules/VD-Installer`), a path that keeps the repo
  name. `version` is the numeric `versionCode` - the engine compares it monotonically and, under
  `profile=hardened`, refuses a manifest older than the installed one.
- VD-Installer ships a single universal zip and packs a single feed from that tree; there are no per-ABI
  variants to fork. The `bin/<abi>/` the live device keeps is already on
  disk, so unchanged binaries are never refetched (content-addressed dedup), and no blob is `reboot`-class
  (VD-Installer is self-contained: no `zygisk/`, no `system/`, no real `sepolicy.rule`), so every update
  applies live.

## Retention (prune orphan blobs)

Blobs are content-addressed and immutable: the packer dedups by sha256 and only ever ADDS, so `blobs/`
grows every release. Keep the feed (and the Pages site) small with `vdlu-gc`, which removes blobs that NO
retained manifest references. Archive each signed manifest first so the GC has version history, then prune
(dry-run by default, `--apply` to delete):

```sh
FEED=<the feed dir produced above>              # manifest.json + blobs/
VDLU=../../VDLiveUpdate                          # canonical producer
mkdir -p "$FEED/manifests"
cp "$FEED/manifest.json" "$FEED/manifests/<versionCode>.json"   # archive the SIGNED manifest
"$VDLU/producer/vdlu-gc" "$FEED" --keep-last 3                  # dry-run: lists orphans
"$VDLU/producer/vdlu-gc" "$FEED" --keep-last 3 --apply          # delete them
```

Retention is by REFERENCE, not age: GC keeps the union of sha256 over the current manifest plus the last 3
archived versions, and never removes a blob a retained release still needs (fail-safe: it refuses to run
with no retained manifest). Deleting a blob frees the Pages site but not git history - keep the public feed
on a dedicated, squashable/orphan branch; blobs are reproducible from the tagged commit by `vdlu-pack`, so
resetting the feed branch loses nothing.

## Publish

Push `vdlu-feed/{manifest.json,blobs/}` to the Pages tree of `VD-Modules` under `VD-Installer/`, in one
spaced batch (never file-by-file live - the GitHub write rules, `MODULO_VDLU.md` §2/§13). Keep the
previous release's feed around to pass as `--prev` next time so `delete[]` prunes removed paths.

**MANDATORY after the push (HARD, STANDARDS 7.2):** prove the LIVE feed head actually advanced, else a
stale feed downgrades devices on boot. Run:

```
.github/scripts/verify-live-feed.sh VD-Installer <versionCode>
```

`verify-live-feed` curls the live `manifest.json` and FAILS if its head != the released `versionCode`. The
feed-name is the VD-Modules DIR name `VD-Installer`, NOT the module id `vdinstaller` (they diverge). A 0
exit is the only proof the feed moved - do not declare the release done until it passes.

## Key rotation

Add the new `vd-<year>.pub` to `module/vdlu/keyring/` **alongside** the old one and sign with the new
`key_id`; the engine accepts any pubkey in the keyring whose id matches the manifest's `key_id`, so a
rotated key never bricks an older install. Drop a retired pubkey only once no reachable device still runs
a manifest signed by it.

---
generated with Claude
