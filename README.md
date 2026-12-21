# SRU ReaScripts

Professional REAPER scripts for sound editing, sound-library metadata, annotation import, batch rendering, and wildlife-audio detection workflows.

## Install With ReaPack

1. Install [ReaPack](https://reapack.com/) for REAPER.
2. In REAPER, open **Extensions > ReaPack > Import repositories...**
3. Add this repository URL:

```text
https://raw.githubusercontent.com/SGMscripts/SRU/refs/heads/master/index.xml
```

4. Open **Extensions > ReaPack > Browse packages**.
5. Search for `SGM` or `Sruthin`, install the scripts you need, then run them from REAPER's Action List.

## Script Catalog

| Area | Script | Purpose | Requirements |
| --- | --- | --- | --- |
| Batch Render | `Batch Render/POLY Smart Batch Render IMGUI sruthin - Auto Cover Art.lua` | Folder-based POLY/stereo batch renders with cover art, UCS metadata, channel-layout patching, child-media sample-rate matching, and a project-saved render queue with per-job output folders. | ReaImGui |
| SFX Detection | `SGM-Perch-BirdNET/SGM Perch and Birdnet Detect .lua` | ReaImGui front-end for Perch v2 and BirdNET detection workflows. | ReaImGui, Python helper files |
| Chirpity | `Chirpity/Chirpity analysis results to reaper regions SGM .lua` | Imports per-item annotation TXT files as REAPER regions. | REAPER |
| Chirpity | `Chirpity/Chirpity Audacity  to reaper  with insertion offset SGM for Single item .lua` | Imports annotation TXT files at the edit cursor as regions. | REAPER |
| Chirpity | `Chirpity/Copy Unique Marker Names in Time Selection to Clipboard SGM .lua` | Copies unique marker and region names from the time selection, sorted by frequency. | SWS Extension |
| Item Editing | `Item/Align Highest Transient (Smart Priority- Hovered Item > Selection SGM v2.lua` | Aligns hovered or selected item transients to the edit cursor with overlap handling. | REAPER |
| Item Editing | `Item/Create Folder Signal Region Item or Stretch Image SGM.lua` | Creates a folder-track region item from child-track signal under the cursor, or stretches an overlapping image item to that range. | REAPER |
| UCS | `Ucsify/Add meta Marker and rename smart SGM.lua` | Renames takes from UCS clipboard data and adds META markers. | SWS Extension |
| UCS | `Ucsify/Meta markers for selected items from ucsify csv SGM.lua` | Creates META markers from UCS CSV rows matching selected item BWF ranges. | SWS Extension |
| UCS | `Ucsify/inject metaddata fileds SGM.lua` | Pre-populates project render metadata fields for UCS/ASWG workflows. | REAPER 6.33+ recommended |

## Repository Layout

```text
.
|-- Chirpity/             Annotation import and marker utility scripts
|-- Batch Render/         POLY batch render and cover-art workflows
|-- Item/                 Item editing utilities
|-- SGM-Perch-BirdNET/    Detection UI script and Python helper files
|-- Ucsify/               UCS metadata and META marker tools
|-- index.xml             ReaPack package index
`-- .github/workflows/    ReaPack validation and index deployment
```

## Development Notes

- Keep every installable script as a standalone `.lua` file with ReaPack metadata at the top.
- Bump the `@version` field when changing script behavior.
- Run `luac -p path/to/script.lua` before release when possible.
- GitHub Actions run `reapack-index --check` on pushes and pull requests.
- The `deploy` workflow updates `index.xml` after changes land on `master`.

## Support

Open an issue with the script name, REAPER version, operating system, installed extensions, and a short description of what happened. Screenshots or a small test project are helpful when the issue depends on project routing or metadata.

## Built-in WAV Channel Labels

POLY Smart Batch Render v3.5 embeds iXML channel names directly in RIFF/RF64 WAV/BWF files using Lua. No Python or BWF MetaEdit installation is needed. The post-write option streams a temporary copy beside the rendered file, so allow free disk space for another copy of that file. Unsupported containers (including Wave64), malformed files, and existing recovery files are skipped with a warning.

Vehicle defaults include `ENG=ENG`, `EXH=EXH`, `ENG-L=ENG-L`, `ENG-R=ENG-R`, and `C=C`. Existing custom values are preserved. Name mono child tracks `Microphone_ENG`, `Microphone_EXH`, etc.; child-track order determines output channel order. `OMNI=C` remains available.

Validation: `lua tests/test_native_ixml.lua` checks audio/chunk preservation, repeated writes, RIFF/RF64 metadata, and replacement failure recovery.

Soundminer displays custom channel labels such as `ENG (1),EXH (2)` in **ixmlTrackLayout**. Its **ChannelLayout** column describes speaker/routing assignments and may show `A1/A2` or `L/R` instead. In v3.6, enabling the post-write option also embeds **Microphone** and **RecType** directly from the active child-track names, without requiring UCS marker settings. Re-scan newly rendered files to import these fields.

Starting in v3.7, built-in iXML post-write is enabled on every launch, even if an older version saved it as disabled. Microphone, RecType and channel names are embedded automatically when rendering WAV/BWF. You can turn post-write off for the current session. Custom microphone names still come from `Microphone_RecType` child-track names; vehicle channel mappings are included. Soundminer custom channel names appear in **ixmlTrackLayout**, while **ChannelLayout** remains the application's separate routing field.

For custom names in Soundminer’s separate **ChannelLayout** column, see [the optional Soundminer Workflow](Soundminer%20Workflows/README.md). The tested workflow writes and embeds `ENG/EXH` using Soundminer itself.

In v3.8, Microphone, RecType and iXML layout values are set immediately before **each** render from that item's active child tracks, independently of the UCS injector toggle. The original project metadata is restored afterward. The enabled post-write step checks the finished WAV and repairs missing or incorrect iXML fields/standard channel names; an already-correct file is left untouched. The separate UCS/ASWG injector remains available for other metadata fields.
