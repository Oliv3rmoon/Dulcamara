<p align="center">
  <img src="docs/images/nocturne-3-banner.jpg" width="100%" alt="Dulcamara 3.0: Nocturne — Project Quicksilver RPG Maker & Ren'Py Player for PS5 (PPSA75483)">
</p>

<h1 align="center">Dulcamara</h1>

<p align="center">
  <strong>RPG Maker 2000/2003 games and Ren'Py visual novels on PS5 — built for a DualSense, a couch, and a big screen.</strong>
</p>

<p align="center">
  <a href="https://github.com/Oliv3rmoon/Dulcamara/releases"><img src="https://img.shields.io/github/v/release/Oliv3rmoon/Dulcamara?style=for-the-badge&color=e82252&labelColor=12131b&label=PUBLIC%20BUILD" alt="Latest public build"></a>
  <a href="https://discord.gg/pSqgRU3YP9"><img src="https://img.shields.io/badge/NIGHTLY-DISCORD-924eff?style=for-the-badge&logo=discord&logoColor=white&labelColor=12131b" alt="Discord: join nightly"></a>
  <a href="https://nightly-insider.nightly-ps5.workers.dev"><img src="https://img.shields.io/badge/NIGHTLY-INSIDER-e82252?style=for-the-badge&labelColor=12131b" alt="nightly insider"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/LICENSE-GPL--3.0-6b7280?style=for-the-badge&labelColor=12131b" alt="License: GPL-3.0-or-later"></a>
  <a href="https://buymeacoffee.com/oliv3rmoon"><img src="https://img.shields.io/badge/SUPPORT-BUY%20A%20COFFEE-e82252?style=for-the-badge&logo=buymeacoffee&logoColor=white&labelColor=12131b" alt="Buy me a coffee"></a>
</p>

<p align="center">
  <a href="https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6"><strong>Download Eclipse 2.1.6 (PS5)</strong></a> ·
  <a href="https://github.com/Oliv3rmoon/Dulcamara/releases">All releases &amp; source archives</a> ·
  <a href="https://discord.gg/pSqgRU3YP9">Join nightly</a>
</p>

> [!IMPORTANT]
> **Project Quicksilver Public Rollout — Dulcamara 3.0: Nocturne (`PPSA75483`) is coming soon alongside Nightshade 2.**
> Dulcamara 3.0 is a major ground-up upgrade currently in active development *(rebuilt self-updater host-tested; broader 3.0 Nocturne features in progress and physical PS5 verification pending)* featuring a completely rebuilt PS5 self-updater (fixing the real-console `v2.1.6` update apply error), **NightMount 2.0** X-Ray & fan telemetry integration, the **Project Quicksilver Nocturne** glass interface, **18 offline Living Seasons**, **DualSense battery % HUD**, a **paired LAN phone companion**, and **one-click redacted diagnostics export**.
> **Current live build:** **[Eclipse 2.1.6 (`v2.1.6`)](https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6)** stays available on GitHub Releases alongside its matching GPL Corresponding Source (`Dulcamara-Eclipse-2.1.6-source.tar.zst`) and `SHA256SUMS`. *(Note: if the in-app updater in `v2.1.6` fails near the end of applying an update on PS5, install `PPSA75483.zip` over FTP/USB using the manual steps below — the 3.0 updater fixes this root-directory sync issue.)*

<p align="center">
  <sub>If Dulcamara works for you, a ⭐ on GitHub helps other PS5 homebrew owners find it.</sub>
</p>

---

## Upcoming: Dulcamara 3.0: Nocturne *(in development · PS5 verification pending)*

<p align="center">
  <img src="docs/images/nocturne-3-hero.jpg" width="100%" alt="Dulcamara 3.0: Nocturne — Project Quicksilver visual showcase for RPG Maker and Ren'Py on PS5">
</p>

- **Bulletproof PS5 Self-Updater:** Rebuilt from the ground up to fix the real-console `v2.1.6` apply failure — handles PS5 nullfs/exFAT root-directory `fsync` and `chmod` semantics safely, preserves `0777` permissions, respects `mount.lnk`, writes `eboot.bin` last with retry protection, keeps rollback bounded, and records `update-last.log` diagnostics.
- **Project Quicksilver Nocturne Glass UI:** Sculpted obsidian-and-crimson glass aesthetic matching Nightshade 2, complete with **18 offline Living Seasons**, custom collections, fast `L2`/`R2` jump navigation, and a new PS5 home tile & background suite.
- **NightMount 2.0 X-Ray & Fan Safety:** Optional loopback link (`127.0.0.1:10101`) showing real-time SoC temperature, memory pressure, and storage activity while keeping fan overrides safely bounded and auto-restored on exit.
- **Couch Polish, Phone Companion & Diagnostics:** Live **DualSense battery % HUD**, paired **LAN phone companion** (with QR pairing and remote controls), and **one-click redacted diagnostics export** for rapid bug reports — all keeping `/data/dulcamara` and `PPSA75483` saves 100% intact.

<details>
<summary><strong>Preview Dulcamara 3.0: Nocturne Pre-Launch Teaser &amp; PS5 Home Tile</strong></summary>

<br>

<p align="center">
  <img src="docs/images/nocturne-3-teaser.jpg" width="100%" alt="Dulcamara 3.0: Nocturne coming soon teaser">
</p>

<p align="center">
  <img src="docs/images/nocturne-3-icon.jpg" width="180" alt="Dulcamara 3.0: Nocturne PS5 Home Screen Icon">
</p>

</details>

---

## Current public release: Eclipse 2.1.6 (`PPSA75483`)

> [!NOTE]
> **[Dulcamara Eclipse 2.1.6](https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6)** moves Ren'Py 8 games to **Ren'Py 8.6.2** (from 8.5.3) on SDL3, building on 2.1.5's PS5 `/data` unlock (`PPSA75483` `lapy.elf` helper), instant settings saves, USB/extended-storage portable libraries (`/mnt/ext0`–`/mnt/ext1`), Control Center Vulkan teardown, `ENOSYS` save backup & itch.io Shelf compatibility, Ren'Py HD bilinear scaling & letterboxing fixes, HTTPS socket-deadline recovery, non-blocking mixer-lock audio top-ups, and triple-buffered Vulkan game frames *(2.1.6 was released without prior physical PS5 testing)*. Grab **[PPSA75483.zip](https://github.com/Oliv3rmoon/Dulcamara/releases/download/v2.1.6/PPSA75483.zip)** (with [matching source](https://github.com/Oliv3rmoon/Dulcamara/releases/download/v2.1.6/Dulcamara-Eclipse-2.1.6-source.tar.zst) and [SHA-256 sums](https://github.com/Oliv3rmoon/Dulcamara/releases/download/v2.1.6/SHA256SUMS)) and share console feedback in [nightly](https://discord.gg/pSqgRU3YP9).

<p align="center">
  <img src="docs/images/eclipse-2.1.5-story.jpg" width="32.5%" alt="Dulcamara Eclipse 2.1.5 Story mode library">
  <img src="docs/images/eclipse-2.1.5-backups.jpg" width="32.5%" alt="Automatic and manual save backup slots">
  <img src="docs/images/eclipse-2.1.5-controls.jpg" width="32.5%" alt="Ren'Py one-handed controls and R3 privacy screen settings">
</p>
<p align="center"><sub>Story mode, automatic save backups, and Ren'Py couch controls — captured from Dulcamara Eclipse 2.1.5's host preview with sample titles.</sub></p>

## What's inside

- **Story mode & Shelf view.** Browse your library like a classic RPG menu with a visual-novel dialogue box, or switch back to the cover shelf anytime in `Settings → Library`.
- **Ren'Py 8, 7 & 6 + RPG Maker 2000/2003 in one app.** Drop a game folder or `.zip` into `games/` and Dulcamara picks the right engine automatically — Ren'Py 8.6 (Python 3.12 + FFmpeg), Ren'Py 7.8 (Python 2.7), or EasyRPG Player (Maniac Patch + Japanese, Korean, Chinese, Cyrillic, and Western encodings).
- **itch.io from the couch.** Install the bundled **itch.io Shelf 1.1** from `Settings → Library` to browse and install free Ren'Py games straight on PS5, or queue direct `.zip` links through `links.txt` or the on-screen keyboard.
- **One-handed controls & instant privacy.** Play visual novels with standard bindings or switch to **Left-hand** / **Right-hand** mode (`Settings → Ren'Py`). Press **R3** anywhere in the app to hide the screen, pause the game, and mute audio. Includes touchpad mouse, R2 fast-forward (x2–x8), per-game key remapping, and per-game sound muting.
- **Zero-stall Vulkan & classic shaders.** Persistent ring-buffered Vulkan frames keep 1080p Ren'Py clean even with shaders off — or layer on CRT Royale, CRT Lottes, CRT Pi, Newpixie, Hyllian NTSC, LCD3x, zfast LCD, or sharp integer scaling.
- **Saves you don't lose.** Five automatic snapshots per game, a verified recovery copy before every restore, and reset-safe portable libraries (`dulcamara/portable.txt`) on USB or extended storage (`/mnt/ext0`, `/mnt/ext1`).
- **Its own slot (`PPSA75483`).** Dedicated PS5 title ID beside vkQuake and every other Nightshade app, single-threaded `/data` unlock via etaHEN / LegacyJB / OnionHEN or the bundled `lapy.elf` helper, live storage diagnostics in `Settings → About`, and SHA-256-verified in-app updates.

## Install

1. Download **`PPSA75483.zip`** from the [Eclipse 2.1.6 release](https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6) and extract it.
2. Copy the **`PPSA75483`** folder to `/data/homebrew/` on your PS5 over FTP and set permissions to `777` recursively. *(If you have an older `PPSA99010` folder or vkQuake installed, leave it untouched.)*
3. Restart NightMount / ShadowMountPlus (or the console) and open **Dulcamara** from the home screen.
4. Copy your RPG Maker or Ren'Py game folders (or `.zip` archives) into `/data/dulcamara/games/`, then press **Square** to scan.

> [!TIP]
> **Keep your library off internal storage (USB or extended drive):** extract [`Dulcamara-USB-library.zip`](https://github.com/Oliv3rmoon/Dulcamara/releases/download/v2.1.6/Dulcamara-USB-library.zip) to the root of one USB or extended drive (creating `dulcamara/portable.txt` and `dulcamara/games/`), connect it, and press **Square** in the library.

<details>
<summary>Controls quick reference</summary>

| Context | Input | Action |
| --- | --- | --- |
| **Library** | `Cross` / `Square` / `Triangle` / `OPTIONS` | Open game · Rescan / retry storage · Sort · Settings |
| **RPG Maker** | `Cross` / `Circle` / `Triangle` / `Touchpad` | Decision · Cancel · Game menu · Dulcamara menu |
| **Ren'Py** | `Cross` / `Circle` / `L1` `R1` / `Square` | Advance · Game menu & back · Rollback / forward · Hide text |
| **Ren'Py** | `L3` / `Touchpad` / `R2` / Hold `OPTIONS` | Toggle cursor · Move & click · Fast-forward · Dulcamara menu |
| **Anywhere** | `R3` *(when enabled in `Settings → Ren'Py`)* | Hide picture, pause gameplay, and mute audio |

</details>

<details>
<summary>Docs, bugs &amp; building from source</summary>

- **[Guide](docs/GUIDE.md):** where games go, controls, settings, updates, and building from source *(complete matching GPL Corresponding Source archives ship alongside every binary release on [GitHub Releases](https://github.com/Oliv3rmoon/Dulcamara/releases))*.
- **[Changelog](docs/CHANGELOG.md)** · [Privacy policy](PRIVACY.md) · [Third-party notices](THIRD_PARTY_NOTICES.md) · [Contributing](CONTRIBUTING.md)
- **Bug reports & requests:** [open an issue](https://github.com/Oliv3rmoon/Dulcamara/issues/new/choose) or drop by [nightly on Discord](https://discord.gg/pSqgRU3YP9). Attach `/data/dulcamara/logs/dulcamara.log` (never attach games).

</details>

## The Nightshade family

<p align="center">
  <img src="docs/images/quicksilver-family-rollout.jpg" width="100%" alt="Project Quicksilver — The Nightshade Family Rollout: all seven sculpted obsidian-glass PS5 homebrew apps">
</p>

All eight public repositories and **NightMount 2.0** by **[Oliv3rmoon](https://github.com/Oliv3rmoon)** are upgrading together under **Project Quicksilver** — one obsidian visual language, one Discord ([nightly](https://discord.gg/pSqgRU3YP9)):

| App | What it is | Title ID / Role |
| --- | --- | --- |
| [**Nightshade 2**](https://github.com/Oliv3rmoon/Nightshade) | Multi-system PS5 emulator hub (**Switch runs on PS5 today**; 31 systems in development, 2 planned). | `PPSA99008` |
| **Dulcamara** *(this repo)* | RPG Maker 2000/2003 & Ren'Py visual novel player — **Dulcamara 3.0: Nocturne** upcoming. | `PPSA75483` |
| [**Physalis**](https://github.com/Oliv3rmoon/Physalis) | Live TV, IPTV playlists, Xtream, MPEG-2, and Plex — **Physalis 2.0: Lantern** upcoming. | `PPSA99003` |
| [**Datura**](https://github.com/Oliv3rmoon/Datura) | Moonlight PC-to-PS5 game streaming up to 4K 120 FPS — **Datura 2.0: Moonbeam** upcoming. | `PPSA99002` |
| [**Mandrake**](https://github.com/Oliv3rmoon/Mandrake) | PlayStation 1 emulation with SwanStation & Beetle PSX — **Mandrake 2.0: Sovereign** upcoming. | `PPSA98510` |
| [**Solanum**](https://github.com/Oliv3rmoon/Solanum) ([catalog](https://oliv3rmoon.github.io/Solanum-Catalog/)) | Open-source PS5 homebrew store backed by 154 SHA-256-pinned apps — **Solanum 1.0: Herbarium** upcoming. | `PPSA76526` |
| [**Petunia**](https://github.com/Oliv3rmoon/Petunia) | Native PS5 internet radio client powered by Radio Browser — **Petunia 1.0: Resonance** upcoming. | `PPSA99017` |
| [**Belladonna 2.0**](https://github.com/Oliv3rmoon/Belladonna) | Nightshade 2's PS5 Vulkan/RADV graphics and frame-pacing stack. | driver library |
| **NightMount 2.0** *(coming with Nightshade 2)* | Drop-in GPL-3.0 Nightshade Edition upgrade of ShadowMountPlus 1.7 with X-Ray telemetry, bounded fan cooling, and home-screen forwarders *(PS5 verification pending)*. | PS5 ELF daemon |

## Credits & license

Built on **[EasyRPG Player](https://easyrpg.org)** & **liblcf**, **[Ren'Py](https://www.renpy.org)** (8.6 & 7.8), **[Mandrake](https://github.com/Oliv3rmoon/Mandrake)** (**darkxex**'s SwanStationPS5, **SynoPiia**'s PSXS5, **BlackBearReloaded**'s ps5-native-app-boilerplate), **[ps5-payload-dev](https://github.com/ps5-payload-dev)**, and **Mihawk-99**'s RADV port. Huge thanks to **Nahida** and the testers in [nightly](https://discord.gg/pSqgRU3YP9) who test builds, catch edge cases, and send logs.

Free software under **[GPL-3.0-or-later](LICENSE)**. Every bundled component keeps its own license in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and inside the app's `licenses/` folder. Complete matching Corresponding Source archives ship alongside every binary release on [GitHub Releases](https://github.com/Oliv3rmoon/Dulcamara/releases). No games, RTPs, or system files are included or downloaded; play games you have the right to use. Unofficial project — not affiliated with EasyRPG, Ren'Py, Enterbrain/Kadokawa, or Sony.

<p align="center">
  <img src="docs/images/nocturne-3-icon.jpg" width="84" alt="Dulcamara 3.0: Nocturne"><br>
  <sub>If Dulcamara works for you, a ⭐ helps other PS5 owners find it.</sub>
</p>
