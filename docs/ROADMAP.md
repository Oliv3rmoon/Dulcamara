# Dulcamara — Release Pace & Roadmap

[← Back to README](../README.md) · [Changelog](CHANGELOG.md) · [Open issues](https://github.com/Oliv3rmoon/Dulcamara/issues)

<p align="center">
  <img src="images/quicksilver-release-pace.jpg" width="100%" alt="The Nightshade Family — Official PS5 Release Pace and Release Roadmap">
</p>

## Official Release Pace

Dulcamara (`PPSA75483`) launches as **Wave 3: VNs & Classics** of the 4-wave **Project Quicksilver** rollout, then runs on the **Bi-weekly Flagship** lane (**Weeks 2 & 4** of the 4-week rotating drop calendar):

| Wave / Cycle | Apps Shipping | Status / Focus |
| :--- | :--- | :--- |
| **Wave 1: Foundation** | **Solanum 1.0: Herbarium** + **NightMount 2.0** | **LIVE Public + Insiders** ([GitHub 1.0.0](https://github.com/Oliv3rmoon/Solanum/releases/tag/1.0.0)) |
| **Wave 2: Media & Stream** | **Datura 2.0**, **Physalis 2.0**, **Petunia 1.0** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 8** |
| **Wave 3: VNs & Classics** | **Dulcamara 3.0: Nocturne** + **Mandrake 2.0: Sovereign** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 8** |
| **Wave 4: Flagship Finale** | **Nightshade 2.0.0 × Belladonna 2.0** | **LIVE on Nightly Insiders** → Public in Solanum **~Dec 10** |
| **Ongoing — Week 2** | **Dulcamara** + **Solanum** | Major VN/RPG engine updates & modular pack milestones |
| **Ongoing — Week 4** | **Dulcamara** *(minor)* + **Physalis** + **Petunia** | Minor VN/RPG polish, game-specific fixes & regressions |

- **24–48h Emergency Hotfixes:** Out-of-band anytime for crashes, Rest Mode failures, broken mounts, or firmware/`kstuff` shifts.
- **Nightly Insider Early Access (3–5 days early):** Verified `nightly` Discord Insiders receive builds at **[nightly-insider.nightly-ps5.workers.dev](https://nightly-insider.nightly-ps5.workers.dev)** alongside complete GPL-3.0 Corresponding Source.
- **Public Distribution:** Dulcamara `3.0.0`+ ships publicly **1-click inside Solanum** via `https://nightly-store.nightly-ps5.workers.dev` (SHA-256 pinned in `Solanum-Catalog`, public GPL-3.0 source at `/v1/source/dulcamara/<tag>/`).

---

## Dulcamara 3.0: Nocturne Engine & Verification Roadmap

- **Built-in Engines (5 Engines — Host/SDK Verified, Physical PS5 Confirmation Underway):**
  - RPG Maker 2000 & 2003 (EasyRPG Player + Maniac Patch)
  - Ren'Py 8 (`8.6.2`) & Ren'Py 7 / 6 (`7.8`) with 4-layer black-bar elimination & 16-byte fast tiling
  - Z-Machine (`.z3`–`.z8`, `.zblorb`) & Glulx (`.ulx`, `.gblorb`) Interactive Fiction with 13-verb DualSense wheel
- **Modular Child Runtime Packs (12 Optional Packs via Solanum & `Settings → Engines`):**
  - `mkxp-z` (RPG Maker XP/VX/VX Ace + RTP Doctor), `rmmv-js` (RPG Maker MV/MZ), NScripter/ONScripter, WOLF RPG Editor, KiriKiri 2/Z, Adventure Game Studio (AGS), LÖVE 2D & Twine, TyranoBuilder, HTML5 / Construct 2 & 3, Adobe Flash (`Ruffle`), Godot 3 & 4, and `GemRB` Infinity Engine (*Baldur's Gate*, *Icewind Dale*, *Planescape: Torment*).
  - Each pack keeps `/data/dulcamara` isolated with zero bundled copyrighted games or RTPs and displays its real hardware status (`Built-in` / `Modular Pack` / `In Development`).
- **Next Up (`3.0.x` Bi-Weekly Milestones):**
  - Promote individual modular engine packs as Insider real-PS5 gameplay logs confirm video, audio, input, and save-backup stability.
  - Continue expanding Ren'Py performance profiling, portable USB/extended-storage ergonomics, and community-requested itch.io / visual-novel quality-of-life improvements.
