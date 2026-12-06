<p align="center">
  <img src="docs/images/nocturne-3-banner.jpg" width="100%" alt="Dulcamara 3.0: Nocturne — Project Quicksilver 17-Engine RPG, Visual Novel & Interactive Fiction Hub for PS5 (PPSA75483)">
</p>

<h1 align="center">Dulcamara</h1>

<p align="center">
  <strong>17-engine RPG, visual novel, interactive fiction &amp; Infinity Engine hub for PS5 — built for a DualSense, a couch, and a big screen.</strong>
</p>

<p align="center">
  <a href="https://nightly-insider.nightly-ps5.workers.dev"><img src="https://img.shields.io/badge/WAVE%203-INSIDER%20LIVE%20(3.0.0)-e82252?style=for-the-badge&labelColor=12131b" alt="Wave 3: Dulcamara 3.0 Nocturne Live on Nightly Insider"></a>
  <a href="https://github.com/Oliv3rmoon/Solanum/releases/tag/1.0.0"><img src="https://img.shields.io/badge/PUBLIC%20VIA-SOLANUM%20(~DEC%208)-924eff?style=for-the-badge&labelColor=12131b" alt="Public via Solanum ~Dec 8"></a>
  <a href="https://discord.gg/pSqgRU3YP9"><img src="https://img.shields.io/badge/NIGHTLY-DISCORD-924eff?style=for-the-badge&logo=discord&logoColor=white&labelColor=12131b" alt="Discord: join nightly"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/LICENSE-GPL--3.0-6b7280?style=for-the-badge&labelColor=12131b" alt="License: GPL-3.0-or-later"></a>
  <a href="https://buymeacoffee.com/oliv3rmoon"><img src="https://img.shields.io/badge/SUPPORT-BUY%20A%20COFFEE-e82252?style=for-the-badge&logo=buymeacoffee&logoColor=white&labelColor=12131b" alt="Buy me a coffee"></a>
</p>

<p align="center">
  <a href="https://nightly-insider.nightly-ps5.workers.dev"><strong>Wave 3 Insider Early Access (3.0: Nocturne)</strong></a> ·
  <a href="docs/ROADMAP.md"><strong>Release Pace &amp; Roadmap</strong></a> ·
  <a href="https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6">Legacy Eclipse 2.1.6</a> ·
  <a href="https://discord.gg/pSqgRU3YP9">Join nightly</a>
</p>

> [!IMPORTANT]
> **Project Quicksilver Wave 3: Dulcamara 3.0: Nocturne (`3.0.0` / `03.000.000` / `PPSA75483`) is LIVE on [Nightly Insider Early Access](https://nightly-insider.nightly-ps5.workers.dev) — launching publicly 1-click inside [Solanum](https://github.com/Oliv3rmoon/Solanum) ~Dec 8!**
> Dulcamara 3.0: Nocturne evolves Dulcamara into a **17-engine RPG, visual novel, interactive fiction, and Infinity Engine hub** (5 built-in engines + 12 modular child runtime packs including `GemRB`), introduces 4-layer black-bar elimination & Ren'Py frame-pacing fixes, rebuilds the PS5 self-updater (fixing the real-console `v2.1.6` update apply error), and adds **NightMount 2.0** X-Ray & fan telemetry, **Project Quicksilver Nocturne** glass UI, **18 offline Living Seasons**, **DualSense battery % HUD**, a **paired LAN phone companion**, and **one-click redacted diagnostics export**. Verified on desktop/host test suites (`385` passed, `7` platform-skipped, `0` failed across `392` host tests) and PS5 SDK cross-compile; **physical PS5 hardware confirmation is actively underway through Nightly Insiders.**
> **How to get it:** Verified `nightly` Discord Insiders can download `3.0.0` (with matching GPL-3.0 Corresponding Source) today at **[nightly-insider.nightly-ps5.workers.dev](https://nightly-insider.nightly-ps5.workers.dev)**. Public launch opens **1-click inside [Solanum 1.0](https://github.com/Oliv3rmoon/Solanum/releases/tag/1.0.0)** via `https://nightly-store.nightly-ps5.workers.dev` (~Dec 8, SHA-256 pinned in `Solanum-Catalog`, public GPL-3.0 source at `/v1/source/dulcamara/3.0.0/`). Legacy **[Eclipse 2.1.6](https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6)** remains archived on GitHub Releases.

<p align="center">
  <sub>If Dulcamara works for you, a ⭐ on GitHub helps other PS5 homebrew owners find it.</sub>
</p>

---

## Dulcamara 3.0: Nocturne *(Wave 3 · Live on Insiders · Public in Solanum ~Dec 8)*

<p align="center">
  <img src="docs/images/nocturne-3-hero.jpg" width="100%" alt="Dulcamara 3.0: Nocturne — Project Quicksilver visual showcase for 17-engine RPGs and visual novels on PS5">
</p>

- **17-Engine RPG, Visual Novel, Interactive Fiction & Infinity Engine Hub:**
  - **5 Built-in Engines:** **RPG Maker 2000 & 2003** (EasyRPG Player + Maniac Patch + multi-encoding), **Ren'Py 8 (`8.6.2`)**, **Ren'Py 7 / 6 (`7.8`)**, **Z-Machine Interactive Fiction** (`.z3`/`.z4`/`.z5`/`.z8`/`.zblorb`), and **Glulx Interactive Fiction** (`.ulx`/`.gblorb`) with a 13-verb DualSense quick-verb wheel.
  - **12 Optional Modular Child Runtime Packs** *(via `Settings → Engines` & Solanum 1.0; zero bundled games or RTPs)*: **RPG Maker XP/VX/VX Ace** (`mkxp-z`), **RPG Maker MV/MZ** (`rmmv-js`), **NScripter/ONScripter**, **WOLF RPG Editor**, **KiriKiri 2/Z**, **Adventure Game Studio (AGS)**, **LÖVE 2D & Twine**, **TyranoBuilder**, **HTML5 / Construct 2 & 3**, **Adobe Flash (`Ruffle`)**, **Godot 3 & 4**, and **Infinity Engine (`GemRB` — *Baldur's Gate*, *Icewind Dale*, *Planescape: Torment*)**, each honestly badged `Built-in` / `Modular Pack` / `In Development`.
- **Black-Bar Elimination & Ren'Py Frame-Pacing:** `ps5-opengl` 16-byte fast detiling cuts CPU readback latency on 1080p Ren'Py scenes, paired with bounded frame handoff, recursive AGC↔RADV GPU gating, Vulkan UI barrier/flush hygiene, and GL pack-state fixes.
- **Bulletproof PS5 Self-Updater:** Rebuilt from the ground up to fix the real-console `v2.1.6` apply failure — handles PS5 nullfs/exFAT root-directory `fsync` and `chmod` semantics safely, preserves `0777` permissions, respects `mount.lnk`, writes `eboot.bin` last with retry protection and post-swap verification, keeps rollback bounded, and records `update-last.log` diagnostics.
- **Project Quicksilver Nocturne Glass UI & NightMount 2.0:** Sculpted obsidian-and-crimson glass aesthetic matching Nightshade 2, **18 offline Living Seasons**, custom collections, fast `L2`/`R2` jump navigation, optional **NightMount 2.0** loopback telemetry (`127.0.0.1:10101`) with bounded fan overrides, **DualSense battery % HUD**, **paired LAN phone companion**, **one-click redacted diagnostics export**, FW `12.xx` cold-boot/Rest Mode hardening, and 5-locale localization — all keeping `/data/dulcamara` and `PPSA75483` saves 100% intact.

<details>
<summary><strong>Preview Dulcamara 3.0: Nocturne Artwork &amp; PS5 Home Tile</strong></summary>

<br>

<p align="center">
  <img src="docs/images/nocturne-3-teaser.jpg" width="100%" alt="Dulcamara 3.0: Nocturne showcase">
</p>

<p align="center">
  <img src="docs/images/nocturne-3-icon.jpg" width="180" alt="Dulcamara 3.0: Nocturne PS5 Home Screen Icon">
</p>

</details>

---

## Release Pace & Roadmap

<p align="center">
  <img src="docs/images/quicksilver-release-pace.jpg" width="100%" alt="The Nightshade Family — Official PS5 Release Pace and Release Roadmap">
</p>

Dulcamara ships as **Wave 3: VNs & Classics** of the 4-wave Project Quicksilver launch, then runs on the **Bi-weekly Flagship** lane (**Weeks 2 & 4** of the 4-week rotating drop calendar — full details in **[docs/ROADMAP.md](docs/ROADMAP.md)**):

| Wave / Cycle | Apps | Status / Lane |
| :--- | :--- | :--- |
| **Wave 1: Foundation** | **Solanum 1.0: Herbarium** + **NightMount 2.0** | **LIVE Public + Insiders** ([GitHub 1.0.0](https://github.com/Oliv3rmoon/Solanum/releases/tag/1.0.0)) |
| **Wave 2: Media & Stream** | **Datura 2.0**, **Physalis 2.0**, **Petunia 1.0** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 8** |
| **Wave 3: VNs & Classics** | **Dulcamara 3.0: Nocturne** *(this repo)* + **Mandrake 2.0: Sovereign** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 8** |
| **Wave 4: Flagship Finale** | **Nightshade 2.0.0 × Belladonna 2.0** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 10** |
| **Ongoing — Week 2** | **Dulcamara** + **Solanum** | **Bi-weekly Flagship** (major engine & feature drop) |
| **Ongoing — Week 4** | **Dulcamara** *(minor)* + **Physalis** + **Petunia** | **Bi-weekly Flagship** (minor VN/RPG polish & fixes) |

- **24–48h Emergency Hotfixes:** Out-of-band anytime for crashes, Rest Mode issues, broken mounts, or firmware/`kstuff` shifts.
- **Nightly Insider Early Access (3–5 days early):** Verified `nightly` Discord Insiders receive every build at **[nightly-insider.nightly-ps5.workers.dev](https://nightly-insider.nightly-ps5.workers.dev)** with matching GPL-3.0 Corresponding Source.

---

## Core features (carrying forward from Eclipse 2.1.6)

<p align="center">
  <img src="docs/images/eclipse-2.1.5-story.jpg" width="32.5%" alt="Dulcamara Story mode library">
  <img src="docs/images/eclipse-2.1.5-backups.jpg" width="32.5%" alt="Automatic and manual save backup slots">
  <img src="docs/images/eclipse-2.1.5-controls.jpg" width="32.5%" alt="Ren'Py one-handed controls and R3 privacy screen settings">
</p>
<p align="center"><sub>Story mode, automatic save backups, and Ren'Py couch controls — captured from Dulcamara Eclipse's host preview with sample titles.</sub></p>

- **Story mode & Shelf view.** Browse your library like a classic RPG menu with a visual-novel dialogue box, or switch back to the cover shelf anytime in `Settings → Library`.
- **itch.io from the couch.** Install the bundled **itch.io Shelf 1.1** from `Settings → Library` to browse and install free Ren'Py games straight on PS5, or queue direct `.zip` links through `links.txt` or the on-screen keyboard.
- **One-handed controls & instant privacy.** Play visual novels with standard bindings or switch to **Left-hand** / **Right-hand** mode (`Settings → Ren'Py`). Press **R3** anywhere in the app to hide the screen, pause the game, and mute audio. Includes touchpad mouse, R2 fast-forward (x2–x8), per-game key remapping, and per-game sound muting.
- **Zero-stall Vulkan & classic shaders.** Persistent ring-buffered Vulkan frames keep 1080p Ren'Py clean even with shaders off — or layer on CRT Royale, CRT Lottes, CRT Pi, Newpixie, Hyllian NTSC, LCD3x, zfast LCD, or sharp integer scaling.
- **Saves you don't lose.** Five automatic snapshots per game, a verified recovery copy before every restore, and reset-safe portable libraries (`dulcamara/portable.txt`) on USB or extended storage (`/mnt/ext0`, `/mnt/ext1`).
- **Its own slot (`PPSA75483`).** Dedicated PS5 title ID beside vkQuake and every other Nightshade app, single-threaded `/data` unlock via etaHEN / LegacyJB / OnionHEN or the bundled `lapy.elf` helper, live storage diagnostics in `Settings → About`, and SHA-256-verified updates.

## Install

### Option A — 1-Click Inside Solanum *(Public ~Dec 8)*
1. Install **[Solanum 1.0: Herbarium + NightMount 2.0](https://github.com/Oliv3rmoon/Solanum/releases/tag/1.0.0)** once on your PS5.
2. Open **Solanum** → **Dulcamara** and select **Install** (and install any optional modular engine packs directly from Solanum or `Settings → Engines`).

### Option B — Nightly Insider Early Access *(Live Today)* or Legacy Manual Install
1. Download **`PPSA75483.zip`** for **Dulcamara 3.0: Nocturne** from **[nightly insider](https://nightly-insider.nightly-ps5.workers.dev)** (verified `nightly` Discord Insiders — complete GPL-3.0 Corresponding Source included), or grab legacy **[Eclipse 2.1.6](https://github.com/Oliv3rmoon/Dulcamara/releases/tag/v2.1.6)** from GitHub Releases, and extract it.
2. Copy the **`PPSA75483`** folder to `/data/homebrew/` on your PS5 over FTP and set permissions to `777` recursively. *(If you have an older `PPSA99010` folder or vkQuake installed, leave it untouched.)*
3. Restart NightMount / ShadowMountPlus (or the console) and open **Dulcamara** from the home screen.
4. Copy your RPG Maker, Ren'Py, interactive fiction, or supported engine game folders (or `.zip` archives) into `/data/dulcamara/games/`, then press **Square** to scan.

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

- **[Release Pace & Roadmap](docs/ROADMAP.md):** 17-engine verification roadmap, bi-weekly flagship pace, and Project Quicksilver schedule.
- **[Guide](docs/GUIDE.md):** where games go, controls, settings, updates, and building from source *(complete matching GPL-3.0 Corresponding Source archives ship with Insider builds, publicly at `https://nightly-store.nightly-ps5.workers.dev/v1/source/dulcamara/<tag>/`, and on legacy [GitHub Releases](https://github.com/Oliv3rmoon/Dulcamara/releases))*.
- **[Changelog](docs/CHANGELOG.md)** · [Privacy policy](PRIVACY.md) · [Third-party notices](THIRD_PARTY_NOTICES.md) · [Contributing](CONTRIBUTING.md)
- **Bug reports & requests:** [open an issue](https://github.com/Oliv3rmoon/Dulcamara/issues/new/choose) or drop by [nightly on Discord](https://discord.gg/pSqgRU3YP9). Attach `/data/dulcamara/logs/dulcamara.log` and `update-last.log` (never attach games).

</details>

## The Nightshade family

<p align="center">
  <img src="docs/images/quicksilver-family-rollout.jpg" width="100%" alt="Project Quicksilver — The Nightshade Family Rollout: all seven sculpted obsidian-glass PS5 homebrew apps">
</p>

All eight public repositories and **NightMount 2.0** by **[Oliv3rmoon](https://github.com/Oliv3rmoon)** ship under **Project Quicksilver** — one obsidian visual language, one Discord ([nightly](https://discord.gg/pSqgRU3YP9)):

| App | What it is | Wave / Status | Title ID / Role |
| --- | --- | --- | --- |
| [**Nightshade 2**](https://github.com/Oliv3rmoon/Nightshade) | Multi-system PS5 emulator hub (Switch verified on PS5; 32 in dev, 1 planned) | **Wave 4** · LIVE Insiders (Public ~Dec 10) | `PPSA99008` |
| **Dulcamara** *(this repo)* | 17-engine RPG, visual novel, IF & Infinity Engine hub (**3.0: Nocturne**) | **Wave 3** · LIVE Insiders (Public ~Dec 8) | `PPSA75483` |
| [**Physalis**](https://github.com/Oliv3rmoon/Physalis) | Live TV, IPTV playlists, Xtream, MPEG-2 & Plex (**2.0: Lantern**) | **Wave 2** · LIVE Insiders (Public ~Dec 8) | `PPSA99003` |
| [**Datura**](https://github.com/Oliv3rmoon/Datura) | Moonlight PC-to-PS5 game streaming up to 4K 120 FPS (**2.0: Moonbeam**) | **Wave 2** · LIVE Insiders (Public ~Dec 8) | `PPSA99002` |
| [**Mandrake**](https://github.com/Oliv3rmoon/Mandrake) | PlayStation 1 emulation with SwanStation & Beetle PSX (**2.0: Sovereign**) | **Wave 3** · LIVE Insiders (Public ~Dec 8) | `PPSA98510` |
| [**Solanum**](https://github.com/Oliv3rmoon/Solanum) ([catalog](https://oliv3rmoon.github.io/Solanum-Catalog/)) | Open-source PS5 homebrew store backed by 155 SHA-256-pinned apps (**1.0: Herbarium**) | **Wave 1** · **LIVE Public + Insiders** | `PPSA76526` |
| [**Petunia**](https://github.com/Oliv3rmoon/Petunia) | Native PS5 internet radio client powered by Radio Browser (**1.0: Resonance**) | **Wave 2** · LIVE Insiders (Public ~Dec 8) | `PPSA99017` |
| [**Belladonna 2.0**](https://github.com/Oliv3rmoon/Belladonna) | Nightshade 2's PS5 Vulkan/RADV graphics & `60 ↔ 120 Hz` pacing stack | **Wave 4** · LIVE Insiders (Public ~Dec 10) | driver library |
| **NightMount 2.0** *(bundled in Wave 1)* | Drop-in GPL-3.0 upgrade of ShadowMountPlus 1.7 with X-Ray telemetry, bounded fan cooling & auto-rescans | **Wave 1** · **LIVE Public + Insiders** | PS5 ELF daemon |

## Credits & license

Built on **[EasyRPG Player](https://easyrpg.org)** & **liblcf**, **[Ren'Py](https://www.renpy.org)** (8.6 & 7.8), **[Mandrake](https://github.com/Oliv3rmoon/Mandrake)** (**darkxex**'s SwanStationPS5, **SynoPiia**'s PSXS5, **BlackBearReloaded**'s ps5-native-app-boilerplate), **[ps5-payload-dev](https://github.com/ps5-payload-dev)**, and **Mihawk-99**'s RADV port. Huge thanks to **Nahida** and the testers in [nightly](https://discord.gg/pSqgRU3YP9) who test builds, catch edge cases, and send logs.

Free software under **[GPL-3.0-or-later](LICENSE)**. Every bundled component keeps its own license in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) and inside the app's `licenses/` folder. Complete matching Corresponding Source archives accompany every Insider build, public Solanum release (`https://nightly-store.nightly-ps5.workers.dev/v1/source/dulcamara/<tag>/`), and legacy [GitHub Release](https://github.com/Oliv3rmoon/Dulcamara/releases). No games, RTPs, or system files are included or downloaded; play games you have the right to use. Unofficial project — not affiliated with EasyRPG, Ren'Py, Enterbrain/Kadokawa, or Sony.

<p align="center">
  <img src="docs/images/nocturne-3-icon.jpg" width="84" alt="Dulcamara 3.0: Nocturne"><br>
  <sub>If Dulcamara works for you, a ⭐ helps other PS5 owners find it.</sub>
</p>
