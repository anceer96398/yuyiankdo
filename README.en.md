# Voice Pack Replacer

> A local voice pack manager and replacer for Android, default tuned for *War Thunder Mobile*; the game voice directory is customizable.
> Version: v6.8　Author: Ance (Anceer)　QQ Group: 1138355572
> License: **Non-commercial use only; commercial use prohibited** (see [LICENSE](LICENSE)); third-party attribution in [NOTICE.md](NOTICE.md)

---

## Introduction

An Android tool built with the Tiecode (结绳) visual development environment. It scans local voice packs, previews `.mp3` previews, overwrites `.bank` files by matching name, imports ZIP packs in batch, groups loose files into a new pack, exports ZIPs for sharing, and downloads packs from an online manifest.

Protected game voice directories are written through, in priority order: Shizuku (shell) → Root (su) → plain file API fallback.

> For study and exchange only. Voice pack assets come from the internet; copyright belongs to their original authors. Commercial use is prohibited.

## Features

- **Local management**: scans leaf-pack folders, lists name/file/size, filters by search, taps to preview `.mp3` and read TXT notes.
- **Same-name overwrite**: copies pack `.bank` files to the game voice directory; backs up originals before overwrite when enabled; result dialog reports success/failure and failed files.
- **Batch ZIP import**: multi-select packed ZIPs, validates format (one top-level pack folder, no nested multi-level directories); renamed backups avoid overwriting; extracted packs are re-read to confirm non-empty.
- **Group loose files**: multi-select `.bank`/`.mp3`, enter pack name and note, group into one new pack with a plain-text info file.
- **Pack to ZIP**: add loose files, enter name and TXT note, export a ZIP; name conflicts get a timestamp suffix; export does not rewrite the source pack's info; the editor can rename multiple `.bank` files one by one.
- **Online download**: loads a public manifest, shows announcements and list, search and single-select download, auto-extracts to the local pack directory; large packs download by segments and merge locally with checksums; custom manifest URL, retry, and update check supported.
- **Blocking download overlay**: while downloading from the detail page, a blocking overlay shows a paper-plane animation, allows cancel, a green check on success and a wrecked-tank notice on failure.
- **Image placeholders**: thumbnails and detail images share loading / missing / failed three-state placeholders with a fade-in transition.
- **Permission detection**: Settings shows Shizuku / Root / All-files access states with Shizuku authorization guidance.

## Structure

```
.
├── src/                # Tiecode window sources (25 .t files; place in project root to build)
├── docs/               # Build notes, pack format spec, API cheatsheet, design docs, tutorial
├── deps/               # Shizuku SDK 13.1.5 (api/provider/aidl/shared aar)
├── archived/           # Shelved and legacy files; NOT part of the build
├── apk/                # Released APKs (release artifacts)
├── packs/              # Voice pack data zips (assets © original authors)
├── manifest.txt        # Online pack manifest: name|intro|version|size|thumb|detail|download-url
├── version.txt         # Current version, release notes, download link
├── LICENSE             # Non-commercial license (commercial use prohibited)
├── NOTICE.md           # Third-party dependency and asset attribution
└── README.md
```

## Getting Started

### End users
1. Download the latest `voicepack_6.8.0.apk` from `apk/`.
2. Allow installing apps from unknown sources in system settings.
3. The package ID differs from older versions; **uninstall any old version before installing** (no over-the-air upgrade).
4. On first launch, check the local pack directory, target directory and authorization status in Settings; preview before replacing.

### Developers (build from source)
1. Create an Android project in the Tiecode IDE and place the 25 `.t` files from `src/` in the project root.
2. Attach the four aar files in `deps/` per the Shizuku SDK guide in `docs/编译说明.md`.
3. Project config: target SDK 28, min SDK 24; use a valid lowercase dotted application ID.
4. After building, verify Provider, SDK, signature and permissions per `docs/文件核对清单.md`.
5. Do **not** place files from `archived/` into the build directory.

## Documentation

| Document | Content |
|---|---|
| `docs/语音包替换器_产品介绍与使用教程.md` | Full user tutorial (Chinese) |
| `docs/编译说明.md` | Project structure, Tiecode notes, Shizuku integration, release verification |
| `docs/开发者建库格式.md` | Manifest format, ZIP layout, info.txt keys, direct-link requirements |
| `docs/结绳_API速查.md` | Tiecode library and utility API cheatsheet |
| `docs/设计方案.md` | Early feature and UI design proposal |
| `docs/在线资源分发方案.md` | Online manifest and distribution plan |
| `docs/Shizuku版_分析报告.md` | Shizuku authorization and channel analysis |

## Pack Format (quick view)

- **Leaf pack**: the archive extracts to one pack folder containing files only, no nested subfolders.
- **File roles**: `.bank` is replaced; `.mp3` is preview-only; `.txt` (`1.txt` / `info.txt`) holds the pack info.
- **Manifest line**: `name|intro|version|size|thumb|detail|download-url`, 7 fields; `#` comments, blank lines ignored, empty fields use `-`, `公告|` starts an announcement line; images may be a pack folder path the app resolves, field 6 may hold the segment count.

## Permission Channels

The game voice directory lives under another app's `Android/data` and is protected by scoped storage. Write priority:

1. **Shizuku authorized** → shell `cp -f` (no Root required, recommended)
2. **Root available and authorized** → `su -c cp -f`
3. **Plain file API** → fallback when the above are unavailable (usually denied in protected dirs)

## License & Attribution

- Source code is licensed under a **non-commercial license; commercial use prohibited** — see [LICENSE](LICENSE). Contact the author for a commercial license.
- This is a custom non-commercial clause, not a standard OSI license such as MIT / Apache / GPL; the platform license badge may show "Unknown". The [LICENSE](LICENSE) text governs the actual terms.
- Third-party libraries and voice pack assets are attributed in [NOTICE.md](NOTICE.md).
- This repository is not affiliated with or endorsed by the War Thunder game publisher.

## Disclaimer

- For study and exchange only; voice pack assets are from the internet and © their original authors. Do not use commercially.
- Enable auto-backup before overwrite; with backup disabled, files are replaced in place — keep your own copies of originals.
- Some game voice directories are restricted by system permissions and may require corresponding access grants.
- Ensure any shared assets are properly licensed and do not infringe others' rights.
