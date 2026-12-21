# POLY custom names in Soundminer ChannelLayout

Soundminer's ChannelLayout is a separate routing field. The REAPER script writes standard iXML channel names, but Soundminer does not import these names into ChannelLayout automatically.

This optional Soundminer Workflow action converts `ENG (1),EXH (2)` from `ixmlTrackLayout` into `ENG/EXH` in `ChannelLayout`. It preserves Microphone, RecType, ixmlTrackLayout, audio and all other database fields. Empty/incomplete channel-name lists are skipped. Use it on recordings where you want custom labels in the routing field; it replaces that field's current value.

## One-time installation

1. Reveal Soundminer's support folder using its own menu (the location varies by version/OS).
2. Copy `POLY iXML to ChannelLayout.lua` into its `Workflows` folder.
3. Open Metadata Workflows; reopen Soundminer if the action is not listed.
4. Add **POLY iXML to ChannelLayout**, followed by Soundminer's built-in **Embed** action.
5. Save as a preset, e.g. **POLY Vehicle Channel Names**.

## For each batch

Render with the REAPER POLY script, scan the files into Soundminer, select the relevant records, and run the saved preset. The Embed action writes Soundminer's own metadata back into the WAV. Distributing these embedded WAVs allows another Soundminer database to import the custom ChannelLayout without running the workflow again.

Verified on the installed Soundminer v7: a separately re-imported test file displayed ChannelLayout `ENG/EXH`, ixmlTrackLayout `ENG (1),EXH (2)`, Microphone `MKH8060,CMIT5U`, and RecType `ENG,EXH`. This is a Soundminer-side step; the standalone REAPER Lua does not generate Soundminer's native metadata wrapper.
