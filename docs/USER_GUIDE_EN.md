# mSLICE: user guide

Version 1.27.1. macOS 14 or later, Apple Silicon. [Version française](GUIDE_UTILISATEUR.md)

mSLICE cuts audio and video files. It can also find scenes, sounds, people and lines in them and turn them into pieces. Originals are never modified.

## Install

1. Download the `.zip` of the [latest release](https://github.com/starbudweiser/mSLICE/releases/latest).
2. Unzip it and drag **mSLICE.app** into Applications.
3. Open a file: drop it on the window, or right-click it in the Finder.

At first launch a ten-step guided tour opens. Replay it from Help ▸ Guided tour. Updates are checked every day and can install on their own.

## Cut

Place the playhead, press `I` for the in point and `O` for the out point: the piece exists. Drag the handles to adjust it, `⌫` deletes it, `⌘Z` undoes. You can keep as many pieces as you like in one file.

| Key | Action |
| --- | --- |
| `I` / `O` | in / out |
| `Space`, `J` `K` `L` | playback, speeds |
| `←` `→`, `⇧←` `⇧→` | one frame, one second |
| `↑` `↓` | next / previous keyframe |
| `[` `]` | previous / next piece |
| `⌘↩` | extract |

The timeline shows thumbnails and the waveform. Zoom with `⌘` + scroll or a pinch.

**Remove gaps** hatches on the timeline the silences that would be cut. The slider goes from Gentle to Tight, and “Apply to pieces” tightens them (`⌘Z` undoes).

## Export

The bottom bar exports at once with the source file's settings. The button next to it opens the options sheet: how many files, which format, which sound, which gaps, where to save and which name.

* **One per piece** creates `name_01`, `name_02`, and so on. **Merge** puts the pieces end to end.
* **No re-encoding** is instant and lossless, but a video only starts on a keyframe. The interface tells you. **Re-encode** cuts frame-exact.
* Video: source format, MP4, MOV, MKV, WebM. Audio: MP3, M4A, WAV, FLAC, AIFF, Opus.
* No existing file is overwritten.

For several files, select them in the Finder and right-click ▸ “Trim start and end with mSLICE…”: remove a number of seconds at the start and end, or the silences.

## Voice only

The speaker button in the player switches between the original sound and a track without music or noise. On export, pick “Voice only” as the sound. The track is computed once per file, then kept. Choose the quality in Settings ▸ Voices only.

| Quality | What it does |
| --- | --- |
| Natural (default) | DeepFilterNet3, built in: the voice stays faithful |
| Strong | macOS voice isolation, then DeepFilterNet3: removes more music, the voice can sound robotic |
| High quality | Mel-Band RoFormer, to download (about 404 MB): almost no trace of the background |

Without the downloaded model, “High quality” falls back to “Natural”.

## People

The People tab offers two optional models: faces (about 60 MB, AuraFace) and voices (about 27 MB, CAM++). Nothing is downloaded without your consent, and the models run on your Mac.

* One row per person, with its own colour. Tick one or several.
* “Keep the moments when they…”: are visible, speak or are alone. Then add them to the pieces or export, one file per person or all merged.
* Right-click: rename, join, split, listen, link a face and a voice, discard.
* Names you give are kept in a library on this Mac and recognised in your next videos. You can switch it off or clear it in Settings ▸ Recognition.

Creatures and costumes are not recognised. Profile, small or blurry faces may be grouped wrongly.

### Search by theme

The “Search by theme” row uses the tools built into macOS to spot scenes (fire, crowd, night, vehicles, etc.) and sounds (speech, music, laughter, etc.). Criteria combine with AND and EXCEPT. “Whole shots” snaps the passages to the cuts.

## Dialogues

The Dialogues tab lists the lines from the file's subtitles, from a subtitle file with the same name next to it, or from macOS 26 transcription. Click “Extract the lines”.

* Each line is matched to a voice, then to a face. Names written in the subtitles come first.
* Double-click to fix the text or the character. You can split a line in two or merge several.
* When you correct a character, mSLICE learns and re-attributes the other lines.
* Outputs: “Add to pieces”, “Export WAV + SRT”, or send to mCASTING.

Lines from films and series are protected by copyright: keep them for private tests.

## Agent

Off by default. Settings ▸ Assistant lets you allow it and choose the engine (Claude Code, Anthropic API or an OpenAI-compatible server). An MCP server (`mslice-mcp`, 23 tools) lets other agents drive mSLICE. The agent creates new files: it deletes and overwrites nothing. With an online engine, what you ask the agent is sent to that service.

## Settings

| Section | Contents |
| --- | --- |
| General | theme, interface and text size, highly legible font. The language follows the Mac |
| Export | numbering, suffix, reveal in Finder, original to the Trash, Finder right-click |
| Recognition | models, models folder, reference library |
| Voices only | isolation quality, high-quality model |
| Assistant | agent and MCP setup |
| Updates | automatic installation, check |

A model already on your Mac (for example in an “AI Models” folder) is reused.

## Troubleshooting

| Problem | What to do |
| --- | --- |
| A piece starts too early | Without re-encoding, the video starts on the previous keyframe. Choose “Re-encode” |
| Two people are merged | Right-click ▸ “Split in two” |
| A wrong name keeps coming back | Fix it, or clear the library |
| Transcription is greyed out | It needs macOS 26. Use subtitles |
| The Finder right-click is missing | System Settings ▸ Extensions ▸ Finder, tick mSLICE |

mSLICE is published under the MIT licence. [Supporting the project](https://github.com/sponsors/starbudweiser) is optional.
