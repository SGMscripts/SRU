# Changelog

All notable repository-level changes are tracked here. Individual ReaPack package changes should also be reflected in each script's `@version` and `@changelog` metadata.

## Unreleased

- POLY v3.8 sets Microphone, RecType and iXML layout values immediately before each render and restores original project metadata afterward. Post-write now verifies/repairs the WAV and leaves already-correct metadata untouched. UCS/ASWG injection remains available.

- Added an optional Soundminer Workflow to copy iXML channel names into ChannelLayout, followed by native Soundminer embedding; verified on re-import.

- POLY v3.7 starts built-in iXML embedding enabled on every launch, overriding old disabled preferences; disabling it now applies only to the current session.

- POLY v3.6 embeds child-track Microphone and RecType in iXML USER fields independently of UCS marker settings. Verified Soundminer imports custom channel names into ixmlTrackLayout; ChannelLayout is a separate routing field.

- Fixed Remember peak display per project v1.1: guard empty/closing projects, replace duplicate instances, and save only changed settings.

- Added `View/SGM - Remember peak display per project.lua` v1.0 to remember project peak display choices locally.
- POLY Smart Batch Render v3.5 writes iXML in Lua with streaming RIFF/RF64 handling, verified temporary files, and rollback on replacement failure; BWF MetaEdit is no longer required.
- Added vehicle channel-label defaults while preserving saved custom mappings.

- Fixed POLY Smart Batch Render v3.4 truncating multichannel source items to stereo; preserve source channel count and route all channels in order.

- Updated POLY Smart Batch Render to v3.3 with a project-saved render queue, per-job output folders and filename patterns, and batch cancellation when a render is cancelled.

- Updated the POLY Smart Batch Render UI to hide advanced ChannelLayout/URL metadata toggles while keeping those writes enabled.
- Added `Item/Create Folder Signal Region Item or Stretch Image SGM.lua`.
- Moved the POLY Smart Batch Render script into the `Batch Render/` folder.
- Reworked the README with ReaPack installation steps, a script catalog, repository layout, and support notes.
- Added contributor guidance and repository hygiene files.
- Ignored bundled Perch/BirdNET helper files from ReaPack package validation.
- Fixed the truncated Chirpity per-item annotation importer so it parses and runs again.
- Cleaned up one script author metadata field.
