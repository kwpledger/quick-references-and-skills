# FFmpeg Quick Reference

**Authored by:** Kevin Pledger

**Verified (and occasionally updated) by:** Claude and ChatGPT/Codex

**Last updated:** December 20, 2026

FFmpeg and ffprobe: convert, compress, trim, join, resize, pull frames, fix audio, handle subtitles, fix color tags. Laid out for Ctrl+F: search for what you want to *do* (convert, cut, extract, burn, rotate, last frame...).

---

## 0. "I Want To..." Index

| I want to... | Section |
| --- | --- |
| See what's inside a file (codec, length, resolution, fps, color tags) | [2](#2-inspect-a-file-ffprobe) |
| Convert MKV / MOV / AVI / WEBM to MP4 | [3](#3-convert-one-format-to-another) · script: [16.3](#163-convert-tomp4ps1--convert-videos-to-mp4-one-after-another) |
| Make a file smaller | [4](#4-compress--control-quality) |
| Cut out a clip / trim the start or end | [5](#5-trim--cut) |
| Join several videos into one | [6](#6-join--concatenate) |
| Resize, crop, rotate, flip, change fps, speed up | [7](#7-resize-crop-rotate-speed) |
| Pull audio out, strip audio, swap audio, fix volume | [8](#8-audio) |
| Grab the last frame, one frame, or one frame per second | [9](#9-frames-images--gifs) |
| Turn images into a video, or a video into a GIF | [9](#9-frames-images--gifs) |
| Add, burn in, or extract subtitles | [10](#10-subtitles) |
| Fix washed-out / wrong colors after upload (color tags) | [11](#11-color-metadata) |
| Do the same thing to every file in a folder | [12](#12-batch-processing) |
| Watermark, screen record, reverse, picture-in-picture | [13](#13-other-handy-recipes) |
| Decode an error message | [15](#15-troubleshooting--gotchas) |

---

## 1. How an FFmpeg Command Is Built

```text
ffmpeg [global options] [input options] -i INPUT [output options] OUTPUT
```

**Order matters.** An option applies to the *next* file named after it. `-ss 10` before `-i` seeks in the input; `-ss 10` after `-i` trims the output. Same option, different behavior.

### 1.1. Options you'll see in almost every command

| Option | Does |
| --- | --- |
| `-i file` | Input file. You can have several. They are numbered from `0`. |
| `-y` | Overwrite the output without asking |
| `-n` | Never overwrite; quit if the output exists |
| `-hide_banner` | Hide the build/version wall of text |
| `-loglevel error` | Show only errors. Pair with `-stats` to keep the progress line. |
| `-c copy` | **Copy** streams without re-encoding (fast, lossless, no quality change) |
| `-c:v` / `-c:a` / `-c:s` | Pick the codec for **v**ideo / **a**udio / **s**ubtitles |
| `-vf "..."` / `-af "..."` | Video / audio filter (resize, crop, volume...) |
| `-map 0:v:0` | Pick a specific stream: input 0, first video stream |
| `-an` / `-vn` / `-sn` | Drop audio / video / subtitles |
| `-t 30` | Stop after 30 seconds of output |

### 1.2. Stream specifiers (what goes after `-map`, `-c:`, etc.)

| Specifier | Means |
| --- | --- |
| `0` | Everything in input 0 |
| `0:v` | All video streams in input 0 |
| `0:a:1` | The **second** audio stream in input 0 (counting starts at 0) |
| `0:s?` | Subtitles in input 0 *if any* (the `?` stops it erroring when there are none) |
| `1:a` | Audio from input 1 (the second `-i`) |

### 1.3. Copy vs re-encode — the one decision behind every command

| | `-c copy` (remux) | Re-encode (`-c:v libx264` etc.) |
| --- | --- | --- |
| Speed | Seconds, even for long videos | Real-time-ish or slower |
| Quality | Identical to the source | Some loss (small at good settings) |
| Can change codec, size, fps, filters? | **No** | Yes |
| Can cut at any frame? | No — only at keyframes | Yes |

**Rule:** If you only need a different container (MKV → MP4) or a rough cut, copy. If you need anything filtered (`-vf`, `-af`), you are re-encoding that stream, and `-c copy` on it will error.

### 1.4. Shell quoting on Windows

| | PowerShell | CMD / `.bat` |
| --- | --- | --- |
| Line continuation | Backtick `` ` `` at end of line | Caret `^` at end of line |
| Paths with spaces | `"C:\My Videos\in.mp4"` | Same |
| `%` in image patterns (`f_%05d.jpg`) | Type as-is | Fine at the prompt; **double it in a `.bat`** — `f_%%05d.jpg` |
| Loop variable | `$f` | `%f` at prompt, `%%f` in a `.bat` |

> FFmpeg prints its progress and info to **stderr**, not stdout. `ffmpeg ... > log.txt` captures nothing. Use `2> log.txt` (or `-report`, which writes a log file next to where you ran it).

### 1.5. Installing / updating on Windows

| Command | Does |
| --- | --- |
| `winget install Gyan.FFmpeg` | Install (includes ffmpeg, ffprobe, ffplay). Open a new terminal afterwards so PATH refreshes. |
| `winget upgrade Gyan.FFmpeg` | Update |
| `ffmpeg -version` | Confirm it's on PATH and see the version |
| `ffmpeg -encoders \| findstr 264` | List available H.264 encoders (`findstr` = Windows `grep`) |
| `ffmpeg -h filter=scale` | Built-in help for any filter |

---

## 2. Inspect a File (ffprobe)

| Goal | Command |
| --- | --- |
| Everything, human-readable | `ffprobe -hide_banner "in.mp4"` |
| Duration in seconds, just the number | `ffprobe -v error -show_entries format=duration -of csv=p=0 "in.mp4"` |
| Codec, size, fps of the first video stream | `ffprobe -v error -select_streams v:0 -show_entries stream=codec_name,width,height,r_frame_rate -of default=nw=1 "in.mp4"` |
| Color tags (see [§11](#11-color-metadata)) | `ffprobe -v error -select_streams v:0 -show_entries stream=pix_fmt,color_range,color_space,color_primaries,color_transfer -of default=nw=1 "in.mp4"` |
| List every stream (video, audio tracks, subtitle tracks) | `ffprobe -v error -show_entries stream=index,codec_type,codec_name:stream_tags=language -of compact "in.mkv"` |
| Exact frame count (slow; decodes the whole file) | `ffprobe -v error -select_streams v:0 -count_frames -show_entries stream=nb_read_frames -of csv=p=0 "in.mp4"` |
| Full detail as JSON (for scripts / pasting to an AI) | `ffprobe -v error -show_format -show_streams -of json "in.mp4"` |
| Quick-play a file | `ffplay "in.mp4"` (`q` quits, `space` pauses, `←/→` seek) |

**Output format shortcuts (`-of`):** `csv=p=0` = bare value · `default=nw=1` = `key=value` lines without `[STREAM]` wrappers · `json` · `compact`.

`r_frame_rate` comes back as a fraction: `30000/1001` = 29.97 fps, `24000/1001` = 23.976 fps.

---

## 3. Convert One Format to Another

### 3.1. Container swap only (fast, lossless)

| From → To | Command |
| --- | --- |
| MKV → MP4 | `ffmpeg -i "in.mkv" -c copy "out.mp4"` |
| MKV → MP4, keep subtitles | `ffmpeg -i "in.mkv" -map 0 -c copy -c:s mov_text "out.mp4"` |
| MOV → MP4 (iPhone footage) | `ffmpeg -i "in.mov" -c copy -movflags +faststart "out.mp4"` |
| MP4 → MKV | `ffmpeg -i "in.mp4" -map 0 -c copy "out.mkv"` |
| TS / M2TS → MP4 | `ffmpeg -i "in.ts" -c copy "out.mp4"` |

Copying only works if the codec is allowed in the new container. If it fails with *"codec not currently supported in container"*, re-encode the offending stream (3.2). MP4 does not accept PGS/ASS subtitles or some audio codecs; MKV accepts almost anything.

### 3.2. Re-encode to a universal MP4 (plays everywhere: browsers, PowerPoint, Storyline, Unity, phones)

```powershell
ffmpeg -i "in.avi" -c:v libx264 -crf 20 -preset medium -pix_fmt yuv420p -c:a aac -b:a 192k -movflags +faststart "out.mp4"
```

| Piece | Why |
| --- | --- |
| `-c:v libx264` | H.264, the most compatible video codec there is |
| `-crf 20` | Quality (lower = better/bigger). See [§4](#4-compress--control-quality). |
| `-pix_fmt yuv420p` | Without it, some sources produce 4:4:4 or 10-bit H.264 that Windows, browsers and phones refuse to play |
| `-c:a aac -b:a 192k` | AAC audio, universally supported |
| `-movflags +faststart` | Moves the index to the front so web players can start before the download finishes |

### 3.3. Other targets

| Target | Command |
| --- | --- |
| H.265 / HEVC (≈ half the size of H.264, less compatible) | `ffmpeg -i in.mp4 -c:v libx265 -crf 26 -preset medium -tag:v hvc1 -c:a copy out.mp4` |
| AV1 (smallest; slower; modern browsers) | `ffmpeg -i in.mp4 -c:v libsvtav1 -crf 32 -preset 6 -c:a libopus -b:a 128k out.mkv` |
| WebM (VP9 + Opus) for the web | `ffmpeg -i in.mp4 -c:v libvpx-vp9 -crf 32 -b:v 0 -c:a libopus out.webm` |
| ProRes 422 HQ for editing (huge files) | `ffmpeg -i in.mp4 -c:v prores_ks -profile:v 3 -c:a pcm_s16le out.mov` |
| Edit-friendly H.264, every frame a keyframe | `ffmpeg -i in.mp4 -c:v libx264 -crf 16 -g 1 -c:a copy out_edit.mp4` |

`-tag:v hvc1` makes HEVC MP4s open in Apple players/QuickTime. `-b:v 0` is required for VP9 to use pure CRF mode.

---

## 4. Compress / Control Quality

### 4.1. CRF — the quality dial (use this by default)

| Encoder | Default | Near-lossless | Good everyday | Small, still decent | Range |
| --- | --- | --- | --- | --- | --- |
| `libx264` | 23 | 16–18 | 20–23 | 26–28 | 0–51 |
| `libx265` | 28 | 18–20 | 24–28 | 30–32 | 0–51 |
| `libsvtav1` | 35 | 20–24 | 28–35 | 38–45 | 0–63 |
| `libvpx-vp9` (with `-b:v 0`) | — | 15–20 | 28–35 | 38–42 | 0–63 |

**Every +6 CRF ≈ half the file size** (x264/x265). Test on a 30-second clip (`-t 30`) before encoding an hour of footage.

### 4.2. Preset — speed vs size

`ultrafast` · `superfast` · `veryfast` · `faster` · `fast` · **`medium`** (default) · `slow` · `slower` · `veryslow`

Slower = smaller file at the **same** quality. It never makes the picture better at the same CRF; it just squeezes harder. `slow` is the usual sweet spot; `veryslow` is rarely worth it.

### 4.3. Hit a specific file size (two-pass)

Target bitrate (kbit/s) ≈ `size in MB × 8192 ÷ seconds` − audio bitrate. Example: 25 MB, 120 s, 128k audio → `25 × 8192 ÷ 120 − 128 ≈ 1578k`.

```powershell
ffmpeg -y -i in.mp4 -c:v libx264 -b:v 1578k -preset slow -pass 1 -an -f null NUL
ffmpeg -i in.mp4 -c:v libx264 -b:v 1578k -preset slow -pass 2 -c:a aac -b:a 128k out.mp4
```

`NUL` is Windows' trash can; on Linux/macOS/Git Bash it's `/dev/null`. Delete the `ffmpeg2pass-0.log*` files afterwards.

### 4.4. Hardware encoding (NVIDIA GPU — much faster, slightly bigger files)

| Codec | Command |
| --- | --- |
| H.264 | `ffmpeg -i in.mp4 -c:v h264_nvenc -preset p5 -rc vbr -cq 23 -b:v 0 -c:a copy out.mp4` |
| HEVC | `ffmpeg -i in.mp4 -c:v hevc_nvenc -preset p5 -rc vbr -cq 26 -b:v 0 -c:a copy out.mp4` |
| AV1 (RTX 40-series and newer) | `ffmpeg -i in.mp4 -c:v av1_nvenc -preset p5 -cq 32 -c:a copy out.mp4` |

Presets run `p1` (fastest) to `p7` (best). Intel: `h264_qsv`. AMD: `h264_amf`. Check what you have with `ffmpeg -encoders | findstr nvenc`.

### 4.5. Quick "just make it smaller" recipes

| Goal | Command |
| --- | --- |
| Smaller, looks the same | `ffmpeg -i in.mp4 -c:v libx264 -crf 23 -preset slow -c:a copy out.mp4` |
| Much smaller, for email/Teams | `ffmpeg -i in.mp4 -vf "scale=-2:720" -c:v libx264 -crf 28 -preset slow -c:a aac -b:a 96k out.mp4` |
| Screen recording / slides (mostly static) | `ffmpeg -i in.mp4 -c:v libx264 -crf 24 -preset slow -tune stillimage -c:a aac -b:a 96k out.mp4` |

---

## 5. Trim & Cut

Times can be seconds (`90`, `90.5`) or `HH:MM:SS.ms` (`00:01:30.500`).

| Goal | Command |
| --- | --- |
| Cut 1:30 → 2:45, **fast** (copy; starts at nearest keyframe) | `ffmpeg -ss 00:01:30 -to 00:02:45 -i in.mp4 -c copy clip.mp4` |
| Same, **frame-accurate** (re-encode) | `ffmpeg -ss 00:01:30 -to 00:02:45 -i in.mp4 -c:v libx264 -crf 18 -c:a aac clip.mp4` |
| First 30 seconds | `ffmpeg -i in.mp4 -t 30 -c copy first30.mp4` |
| Everything after 0:10 (drop an intro) | `ffmpeg -ss 10 -i in.mp4 -c copy no_intro.mp4` |
| Last 15 seconds | `ffmpeg -sseof -15 -i in.mp4 -c copy last15.mp4` |
| Drop the last 5 seconds | Get the duration ([§2](#2-inspect-a-file-ffprobe)), then `-t <duration − 5>` |
| Split into 10-minute pieces | `ffmpeg -i in.mp4 -c copy -f segment -segment_time 600 -reset_timestamps 1 part_%03d.mp4` |

| Option | Means |
| --- | --- |
| `-ss` | Start time. **Before** `-i` = fast seek (normal choice). |
| `-to` | End time (a position, not a length) |
| `-t` | Duration (a length) |
| `-sseof` | Start time counted back from the end (negative number) |

> **Why does my copy-cut start with a frozen or black second?** `-c copy` can only begin on a keyframe, which may be a few seconds before your `-ss`. Re-encode when the exact frame matters.

---

## 6. Join / Concatenate

### 6.1. Same codec, size and fps (e.g. clips from the same camera, or pieces you split) — fast, no re-encode

1. Make `list.txt` in the same folder:

   ```text
   file 'part1.mp4'
   file 'part2.mp4'
   file 'part3.mp4'
   ```

2. Run:

   ```powershell
   ffmpeg -f concat -safe 0 -i list.txt -c copy joined.mp4
   ```

**Build `list.txt` from every MP4 in the folder (PowerShell 7):**

```powershell
Get-ChildItem *.mp4 | Sort-Object Name | ForEach-Object { "file '$($_.FullName)'" } | Set-Content list.txt
```

`-safe 0` allows full paths and odd characters. A filename with an apostrophe (`Kevin's clip.mp4`) breaks the list; rename it, or write the apostrophe as `'\''`.

### 6.2. Different sizes, fps or codecs — re-encode with the concat filter

```powershell
ffmpeg -i a.mp4 -i b.mp4 -filter_complex "[0:v]scale=1920:1080,setsar=1,fps=30[v0];[1:v]scale=1920:1080,setsar=1,fps=30[v1];[v0][0:a][v1][1:a]concat=n=2:v=1:a=1[v][a]" -map "[v]" -map "[a]" -c:v libx264 -crf 20 -c:a aac joined.mp4
```

Every input needs an audio stream for `a=1` to work. If one is silent, give it one first: [§8](#8-audio), "Add silent audio".

---

## 7. Resize, Crop, Rotate, Speed

All of these are filters, so the video is re-encoded. Add `-c:v libx264 -crf 20 -c:a copy` (or similar) to the commands below.

### 7.1. Resize

| Goal | `-vf` value |
| --- | --- |
| 1080p, keep aspect ratio | `scale=-2:1080` |
| 1280 wide, keep aspect ratio | `scale=1280:-2` |
| Exactly 1920×1080 (may stretch) | `scale=1920:1080` |
| Fit inside 1920×1080, add black bars (letterbox) | `scale=1920:1080:force_original_aspect_ratio=decrease,pad=1920:1080:(ow-iw)/2:(oh-ih)/2` |
| Fill 1920×1080, crop the overflow | `scale=1920:1080:force_original_aspect_ratio=increase,crop=1920:1080` |
| Half size | `scale=iw/2:-2` |

Use `-2`, not `-1`: H.264 needs even dimensions, and `-2` rounds to the nearest even number.

### 7.2. Crop, pad, rotate, flip

| Goal | `-vf` value |
| --- | --- |
| Crop to W×H starting at X,Y | `crop=W:H:X:Y` |
| Crop center 1080×1080 square | `crop=1080:1080` (centered when X,Y are omitted) |
| Landscape → vertical 9:16 (center cut) | `crop=ih*9/16:ih` |
| Find black bars to crop automatically | `ffmpeg -i in.mp4 -t 10 -vf cropdetect -f null NUL` then read the suggested `crop=` |
| Rotate 90° clockwise | `transpose=1` |
| Rotate 90° counter-clockwise | `transpose=2` |
| Rotate 180° | `transpose=1,transpose=1` (or `hflip,vflip`) |
| Mirror left↔right / flip upside down | `hflip` / `vflip` |
| Fix a phone video that plays sideways, no re-encode | `ffmpeg -display_rotation 90 -i in.mp4 -c copy out.mp4` (rotation is metadata; try `-90` if wrong) |

### 7.3. Frame rate & speed

| Goal | Command |
| --- | --- |
| Change to 30 fps (drops/duplicates frames) | `-vf fps=30` |
| 2× speed, video and audio | `ffmpeg -i in.mp4 -filter_complex "[0:v]setpts=0.5*PTS[v];[0:a]atempo=2.0[a]" -map "[v]" -map "[a]" out.mp4` |
| Half speed (slow motion) | `setpts=2.0*PTS` and `atempo=0.5` |
| 10× timelapse, no audio | `ffmpeg -i in.mp4 -vf "setpts=PTS/10" -an out.mp4` |

`setpts` multiplier is the **inverse** of the speed (0.5 = twice as fast). `atempo` is the speed itself, and it accepts 0.5–100; chain it for slower than 0.5 (`atempo=0.5,atempo=0.5` = quarter speed).

---

## 8. Audio

| Goal | Command |
| --- | --- |
| Extract audio, no re-encode (AAC from MP4) | `ffmpeg -i in.mp4 -vn -c:a copy out.m4a` |
| Extract audio as MP3 | `ffmpeg -i in.mp4 -vn -c:a libmp3lame -q:a 2 out.mp3` |
| Extract audio as WAV (for editing / transcription) | `ffmpeg -i in.mp4 -vn -c:a pcm_s16le -ar 48000 out.wav` |
| 16 kHz mono WAV (Whisper / speech-to-text) | `ffmpeg -i in.mp4 -vn -ac 1 -ar 16000 out.wav` |
| Remove audio (silent video) | `ffmpeg -i in.mp4 -c copy -an silent.mp4` |
| Replace audio with a new track | `ffmpeg -i video.mp4 -i voice.wav -map 0:v -map 1:a -c:v copy -c:a aac -shortest out.mp4` |
| Mix background music under existing audio | `ffmpeg -i video.mp4 -i music.mp3 -filter_complex "[1:a]volume=0.2[m];[0:a][m]amix=inputs=2:duration=first[a]" -map 0:v -map "[a]" -c:v copy -c:a aac out.mp4` |
| Add silent audio (some tools need an audio track) | `ffmpeg -i in.mp4 -f lavfi -i anullsrc=r=48000:cl=stereo -c:v copy -c:a aac -shortest out.mp4` |
| Louder / quieter | `-af "volume=1.5"` / `-af "volume=0.5"` / `-af "volume=6dB"` |
| Normalize loudness (YouTube/podcast ≈ −14/−16 LUFS) | `ffmpeg -i in.mp4 -c:v copy -af loudnorm=I=-16:TP=-1.5:LRA=11 -c:a aac out.mp4` |
| Measure loudness only | `ffmpeg -i in.mp4 -af ebur128 -f null NUL` (summary at the end) |
| Stereo → mono | `-ac 1` |
| Pick the 2nd audio track (MKV with several languages) | `-map 0:v -map 0:a:1` |
| Fix audio that drifts / is 0.3 s late | `ffmpeg -i in.mp4 -itsoffset -0.3 -i in.mp4 -map 0:v -map 1:a -c copy out.mp4` (negative = audio earlier) |
| Convert audio file to audio file | `ffmpeg -i in.flac -c:a libmp3lame -q:a 2 out.mp3` |

**MP3 `-q:a`:** 0 = best (~245 kbps), 2 = ~190 kbps (transparent for most people), 5 = ~130 kbps. For AAC use `-b:a 128k`/`192k`/`256k`.

---

## 9. Frames, Images & GIFs

### 9.1. Single frames

| Goal | Command |
| --- | --- |
| Frame at 0:42 as PNG | `ffmpeg -ss 00:00:42 -i in.mp4 -frames:v 1 frame.png` |
| Frame at 0:42 as high-quality JPG | `ffmpeg -ss 00:00:42 -i in.mp4 -frames:v 1 -q:v 2 frame.jpg` |
| **Last frame (fast)** | `ffmpeg -sseof -3 -i in.mp4 -update 1 -q:v 2 last.jpg` |
| **Last frame as PNG** — what `Get-LastFrame.ps1` does | `ffmpeg -sseof -3 -i in.mp4 -map 0:v:0 -fps_mode passthrough -update 1 last.png` |
| First frame | `ffmpeg -i in.mp4 -frames:v 1 first.png` |
| Best "thumbnail" frame from the first part | `ffmpeg -i in.mp4 -vf thumbnail -frames:v 1 thumb.png` |

`-update 1` keeps overwriting one image file, so whatever is written last (the final frame) is what stays. `-q:v` for JPG: 2 = excellent, 31 = worst.

### 9.2. Many frames

| Goal | Command |
| --- | --- |
| One frame per second (what analyze-video Step 6 does) | `ffmpeg -i in.mp4 -vf fps=1 frames\f_%05d.jpg` |
| One frame every 10 seconds | `-vf fps=1/10` |
| Every single frame | `ffmpeg -i in.mp4 frames\f_%06d.png` |
| Only at scene changes | `ffmpeg -i in.mp4 -vf "select='gt(scene,0.3)'" -fps_mode vfr scenes\s_%04d.jpg` |
| Contact sheet, 5×4 grid of 320-px thumbnails (analyze-video Step 7) | `ffmpeg -i frames\f_%05d.jpg -vf "scale=320:-1,tile=5x4" sheets\sheet_%03d.jpg` |
| Single contact sheet straight from a video (1 tile per 10 s) | `ffmpeg -i in.mp4 -vf "fps=1/10,scale=320:-1,tile=6x5" -frames:v 1 sheet.jpg` |

The output folder must **already exist**; FFmpeg won't create it. `%05d` = 5-digit counter (`00001`). In a `.bat`, write `%%05d`. If the filename itself contains `%`, write it as `%%`.

### 9.3. Images → video

| Goal | Command |
| --- | --- |
| Numbered images → video at 30 fps | `ffmpeg -framerate 30 -i img_%04d.png -c:v libx264 -crf 18 -pix_fmt yuv420p out.mp4` |
| One still image + audio → video (podcast/YouTube) | `ffmpeg -loop 1 -i cover.png -i audio.mp3 -c:v libx264 -tune stillimage -pix_fmt yuv420p -c:a aac -shortest out.mp4` |
| One still image → 5-second video | `ffmpeg -loop 1 -i slide.png -t 5 -c:v libx264 -pix_fmt yuv420p -vf "scale=-2:1080" out.mp4` |

### 9.4. Video → GIF (good-looking, small)

```powershell
ffmpeg -ss 5 -t 4 -i in.mp4 -vf "fps=12,scale=480:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse" -loop 0 out.gif
```

The `palettegen`/`paletteuse` pair builds a custom 256-color palette for the clip. Without it, GIFs come out banded and grainy. Lower `fps` and `scale` to shrink the file. `-loop 0` = loop forever.

---

## 10. Subtitles

| Goal | Command |
| --- | --- |
| Add soft subs to MP4 (toggleable) | `ffmpeg -i in.mp4 -i subs.srt -map 0 -map 1 -c copy -c:s mov_text -metadata:s:s:0 language=eng out.mp4` |
| Add soft subs to MKV | `ffmpeg -i in.mkv -i subs.srt -map 0 -map 1 -c copy out.mkv` |
| **Burn in** (always visible, re-encodes) | `ffmpeg -i in.mp4 -vf "subtitles=subs.srt" -c:a copy out.mp4` |
| Burn in with bigger, styled text | `-vf "subtitles=subs.srt:force_style='FontName=Arial,FontSize=24,Outline=2'"` |
| Burn in the subs that are already inside an MKV | `-vf "subtitles=in.mkv:si=0"` (`si` = subtitle track index) |
| Extract the first subtitle track to SRT | `ffmpeg -i in.mkv -map 0:s:0 subs.srt` |
| Convert SRT ↔ VTT | `ffmpeg -i subs.srt subs.vtt` |
| Remove all subtitle tracks | `ffmpeg -i in.mkv -map 0 -map -0:s -c copy out.mkv` |

> **Burn-in path trap on Windows:** the `subtitles=` filter chokes on `C:\...` (the colon and backslashes need escaping). Easiest fix: `cd` into the folder that holds the `.srt` and use just the filename.

---

## 11. Color Metadata

### 11.1. What the recolor batch file is doing

Videos carry **tags** that tell players how to interpret the colors: *primaries*, *transfer characteristics* (gamma), and *matrix coefficients*. If they're missing (`unknown` in ffprobe), each player guesses, and that is why the same file can look washed out or over-saturated in one app and fine in another. The value `1` for all three means **BT.709**, the standard for HD/SDR video.

`recolor-h.264-videos.bat` writes those tags into the H.264 stream **without re-encoding** (`-c copy` + the `h264_metadata` bitstream filter). The pixels don't change; only the labels do. ffprobe is only used at the end to print each output's duration as a sanity check.

| Goal | Command |
| --- | --- |
| Check the current tags | See [§2](#2-inspect-a-file-ffprobe) "Color tags" |
| Tag H.264 as BT.709, no re-encode (the batch file) | `ffmpeg -i in.mp4 -c copy -bsf:v "h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1" out.mp4` |
| Same for H.265 / HEVC | `-bsf:v "hevc_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1"` |
| Tag as BT.709 while re-encoding anyway | `-color_primaries bt709 -color_trc bt709 -colorspace bt709` |
| Mark as limited (TV) range | add `-color_range tv` (full/PC range = `pc`) |
| Actually **convert** pixels from BT.601 to BT.709 | `-vf "colorspace=all=bt709:iall=bt601-6-625"` (re-encodes) |

### 11.2. Common tag values

| Number | Name | Typical source |
| --- | --- | --- |
| 1 | BT.709 | HD / SDR video, screen recordings, most of what you'll handle |
| 5 / 6 | BT.601 (PAL / NTSC) | SD video, some older webcams |
| 9 | BT.2020 primaries | HDR / wide color |
| 16 | PQ (SMPTE 2084) transfer | HDR10 |
| 18 | HLG transfer | HDR from phones / broadcast |
| 2 | Unspecified | The "player, guess" value — what you're fixing |

**HDR phone footage → normal SDR video** (if it looks gray and flat after conversion), requires an FFmpeg build with `zscale` (the gyan.dev builds have it):

```powershell
ffmpeg -i hdr.mov -vf "zscale=t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,tonemap=hable:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p" -c:v libx264 -crf 18 -c:a copy sdr.mp4
```

It only works on footage that is actually tagged HDR (ffprobe shows `color_transfer=smpte2084` or `arib-std-b67`). On ordinary SDR video it fails with `no path between colorspaces`.

---

## 12. Batch Processing

### 12.1. PowerShell 7 — every MP4 in the current folder → `out\` subfolder

```powershell
New-Item -ItemType Directory -Force out | Out-Null
Get-ChildItem *.mp4 | ForEach-Object {
    ffmpeg -hide_banner -loglevel error -stats -y -i $_.FullName `
        -c:v libx264 -crf 23 -preset slow -c:a copy `
        (Join-Path out $_.Name)
}
```

Change the format by changing the extension: `(Join-Path out ($_.BaseName + '.mp4'))` with `Get-ChildItem *.mkv`.

### 12.2. CMD / `.bat` — same idea

```bat
@echo off
cd /d "%~dp0"
if not exist out mkdir out
for %%f in (*.mkv) do ffmpeg -y -i "%%f" -c copy "out\%%~nf.mp4"
pause
```

| `.bat` piece | Means |
| --- | --- |
| `cd /d "%~dp0"` | Run in the folder the `.bat` lives in, so you can just double-click it |
| `%%f` | Full filename (`clip.mkv`) |
| `%%~nf` | Name without extension (`clip`) |
| `%%~xf` | Extension only (`.mkv`) |
| `%%~nxf` | Name + extension, without the folder |

### 12.3. Bash (Git Bash / WSL / macOS)

```bash
mkdir -p out && for f in *.mkv; do ffmpeg -y -i "$f" -c copy "out/${f%.*}.mp4"; done
```

---

## 13. Other Handy Recipes

| Goal | Command |
| --- | --- |
| Watermark / logo, bottom-right, 20 px margin | `ffmpeg -i in.mp4 -i logo.png -filter_complex "overlay=W-w-20:H-h-20" -c:a copy out.mp4` |
| Picture-in-picture (cam over screen, top-right, 25% size) | `ffmpeg -i screen.mp4 -i cam.mp4 -filter_complex "[1:v]scale=iw/4:-2[pip];[0:v][pip]overlay=W-w-20:20" -c:a copy out.mp4` |
| Side by side | `ffmpeg -i left.mp4 -i right.mp4 -filter_complex hstack out.mp4` (same height required; `vstack` stacks vertically) |
| Burn a text label | `-vf "drawtext=text='DRAFT':fontsize=48:fontcolor=white@0.6:x=20:y=20:fontfile=C\\:/Windows/Fonts/arial.ttf"` |
| Fade in 1 s at start | `-vf "fade=t=in:st=0:d=1" -af "afade=t=in:st=0:d=1"` |
| Fade out over the last 2 s of a 60-s video | `-vf "fade=t=out:st=58:d=2" -af "afade=t=out:st=58:d=2"` |
| Reverse a short clip | `ffmpeg -i in.mp4 -vf reverse -af areverse out.mp4` (loads it all into RAM; keep clips short) |
| Blur a region (e.g. a name badge) | `-filter_complex "[0:v]crop=200:60:100:400,boxblur=10[b];[0:v][b]overlay=100:400"` |
| Denoise grainy footage | `-vf hqdn3d` |
| Stabilize shaky footage (two passes) | `ffmpeg -i in.mp4 -vf vidstabdetect -f null NUL` then `ffmpeg -i in.mp4 -vf vidstabtransform=smoothing=30 out.mp4` |
| Record the Windows desktop | `ffmpeg -f gdigrab -framerate 30 -i desktop -c:v libx264 -preset ultrafast -crf 23 rec.mkv` (`q` stops) |
| Strip all metadata (GPS, camera info) | `ffmpeg -i in.mp4 -map_metadata -1 -c copy out.mp4` |
| Set the title metadata | `ffmpeg -i in.mp4 -metadata title="My Title" -c copy out.mp4` |
| Check a file for corruption | `ffmpeg -v error -i in.mp4 -f null NUL` (no output = clean) |
| Download an HLS stream (`.m3u8`) to MP4 | `ffmpeg -i "https://.../playlist.m3u8" -c copy out.mp4` (yt-dlp is usually easier) |

> Recording to `.mkv` rather than `.mp4` means a crash or power cut still leaves a playable file. Remux to MP4 afterwards with `-c copy`.

---

## 14. Codec & Container Cheat Sheet

| Container | Holds | Use it for |
| --- | --- | --- |
| `.mp4` | H.264, H.265, AV1 video; AAC, MP3 audio; `mov_text` subs | Sharing, web, PowerPoint, Storyline, Unity |
| `.mkv` | Almost anything, multiple audio/sub tracks | Archiving, recording, anything MP4 rejects |
| `.mov` | Same as MP4, plus ProRes | Apple / editing workflows |
| `.webm` | VP8/VP9/AV1 + Vorbis/Opus | Web-only video |
| `.ts` | H.264/H.265 + AAC | Broadcast / streaming chunks |
| `.gif` | 256-color frames, no audio | Short loops in docs and chat |

| Video codec | Encoder name | Notes |
| --- | --- | --- |
| H.264 / AVC | `libx264` | Plays everywhere. Default choice. |
| H.265 / HEVC | `libx265` | About half the size; some browsers/older PCs can't play it |
| AV1 | `libsvtav1` (fast), `libaom-av1` (slow) | Smallest; slow to encode; modern players only |
| VP9 | `libvpx-vp9` | WebM / YouTube |
| ProRes | `prores_ks` | Editing intermediate; enormous files |

| Audio codec | Encoder name | Notes |
| --- | --- | --- |
| AAC | `aac` | Default for MP4 |
| MP3 | `libmp3lame` | Universal audio-only files |
| Opus | `libopus` | Best quality per bit; WebM/MKV |
| WAV / PCM | `pcm_s16le` (16-bit), `pcm_s24le` (24-bit) | Uncompressed, for editing |
| FLAC | `flac` | Lossless, compressed |

---

## 15. Troubleshooting & Gotchas

| Symptom / message | Fix |
| --- | --- |
| `'ffmpeg' is not recognized...` | Not on PATH. Reinstall via winget ([§1.5](#15-installing--updating-on-windows)) and open a **new** terminal. |
| `Filtergraph ... was specified ... but codec copy was selected` | You used `-vf`/`-af` with `-c copy`. Filters need a re-encode of that stream. |
| `codec not currently supported in container` | Copy into a container that can't hold that codec. Use `.mkv`, or re-encode the stream (often audio or subs: `-c:a aac`, `-c:s mov_text`). |
| `width not divisible by 2` / `height not divisible by 2` | Use `scale=-2:720` instead of `-1`, or add `-vf "pad=ceil(iw/2)*2:ceil(ih/2)*2"`. |
| Plays in VLC but not in Windows / browser / PowerPoint | Add `-pix_fmt yuv420p` and re-encode to H.264 + AAC ([§3.2](#32-re-encode-to-a-universal-mp4-plays-everywhere-browsers-powerpoint-storyline-unity-phones)). |
| Copy-cut starts frozen or black | Keyframe issue; re-encode the cut ([§5](#5-trim--cut)). |
| Output has no audio after `-map` | Once you use any `-map`, nothing is auto-picked. Map the audio too: `-map 0:v -map 0:a`. |
| Only one audio track came across from an MKV | FFmpeg picks one stream per type by default. Use `-map 0` to keep everything. |
| `Unable to find a suitable output format` | Missing or misspelled output extension. |
| Colors look different from the source | Missing color tags ([§11](#11-color-metadata)) or HDR source needing tone mapping |
| Image sequence: `No such file or directory` for `f_%05d.jpg` | Output folder doesn't exist. Create it first. |
| Batch file breaks on `%05d` or a `%` in a filename | Double every `%` in a `.bat`: `%%05d`. |
| Subtitles burn-in fails on a `C:\` path | `cd` to the folder and use the bare filename ([§10](#10-subtitles)). |
| `Non-monotonous DTS` warnings | Usually harmless on copy. If output stutters, re-encode, or add `-fflags +genpts` before `-i`. |
| `-vsync is deprecated` | Use `-fps_mode` (`passthrough`, `cfr`, `vfr`) instead. |
| Huge output file | You probably encoded without `-crf` to a lossless/PCM codec, or used `-c:v png`/ProRes. |
| Prompt `File 'out.mp4' already exists. Overwrite? [y/N]` | Add `-y` (overwrite) or `-n` (skip) for scripts. |
| Want to stop an encode cleanly | Press `q` (not Ctrl+C) so FFmpeg finishes writing the file's index. |

---

## 16. My Scripts

### 16.1. `Get-LastFrame.ps1` — save the last frame of a video as PNG

Prompts for a path (pasted quotes are stripped), then writes `<name>-last-frame.png` next to the video.

```powershell
$video = (Read-Host "Paste the full video path").Trim().Trim('"')

if (-not (Test-Path -LiteralPath $video -PathType Leaf)) {
    throw "File not found: $video"
}

$video = (Get-Item -LiteralPath $video).FullName
$folder = Split-Path -LiteralPath $video
$name = [System.IO.Path]::GetFileNameWithoutExtension($video)
$output = Join-Path $folder "$name-last-frame.png"

ffmpeg -hide_banner -loglevel error -stats -y `
    -sseof -3 `
    -i "$video" `
    -map 0:v:0 `
    -fps_mode passthrough `
    -update 1 `
    "$output"

if ($LASTEXITCODE -ne 0) {
    throw "FFmpeg failed to extract the last frame."
}

Write-Host "Saved: $output"
```

`-sseof -3` jumps to 3 seconds before the end, so FFmpeg only decodes those last few seconds instead of the whole video. It then keeps overwriting the PNG (`-update 1`), so the final frame is what stays. The result is the same frame a full decode gives (checked on a 20-second and a 1.5-second clip; videos shorter than 3 seconds just start from the beginning).

### 16.2. `recolor-h.264-videos.bat` — tag every MP4 in the folder as BT.709

Drop it in a folder of MP4s and double-click. Tagged copies go to `out\`, then it lists each output's duration. Explained in [§11.1](#111-what-the-recolor-batch-file-is-doing).

```bat
@echo off
cd /d "%~dp0"
if not exist out mkdir out
for %%f in (*.mp4) do ffmpeg -y -i "%%f" -c copy -bsf:v "h264_metadata=colour_primaries=1:transfer_characteristics=1:matrix_coefficients=1" -movflags +faststart "out\%%f"
echo.
echo Durations:
for %%f in (out\*.mp4) do (
  for /f %%d in ('ffprobe -v error -show_entries format^=duration -of csv^=p^=0 "%%f"') do echo   %%~nxf  %%d
)
pause
```

Only works on **H.264** MP4s. For HEVC files, swap `h264_metadata` for `hevc_metadata`.

### 16.3. `Convert-ToMp4.ps1` — convert videos to MP4, one after another

Asks for a video path, saves `<name>.mp4` in the same folder, then asks whether to convert another. Any answer starting with `y` loops back; anything else ends the script.

- **Already H.264** (8-bit 4:2:0) with AAC/MP3 audio or no audio: repackaged with `-c copy`. Seconds, no quality change.
- **Anything else** (AVI, WEBM, MOV, HEVC...): re-encoded with the universal settings from [§3.2](#32-re-encode-to-a-universal-mp4-plays-everywhere-browsers-powerpoint-storyline-unity-phones) (H.264 CRF 20 + AAC 192k).
- An **MP4 input** is saved as `<name>-converted.mp4`, since FFmpeg can't overwrite the file it's reading.
- Asks before overwriting an existing output. A wrong path prints "File not found" instead of ending the script.
- Keeps the first video and first audio track only; subtitles and extra audio tracks are dropped.

```powershell
# Convert-ToMp4.ps1
# Asks for a video path, converts it to MP4 in the same folder, then offers to do another.
# Requires ffmpeg and ffprobe on PATH (winget install Gyan.FFmpeg).
# Works in Windows PowerShell 5.1 and PowerShell 7.

function Get-StreamInfo($path, $selector, $entries) {
    $result = ffprobe -v error -select_streams $selector -show_entries "stream=$entries" -of csv=p=0 "$path"
    if ($result) { return ($result | Select-Object -First 1).Trim() } else { return "" }
}

do {
    Write-Host ""
    $video = (Read-Host "Paste the full path of the video to convert").Trim().Trim('"')

    if (-not (Test-Path -LiteralPath $video -PathType Leaf)) {
        Write-Host "File not found: $video" -ForegroundColor Red
    }
    else {
        $video  = (Get-Item -LiteralPath $video).FullName
        $folder = Split-Path -LiteralPath $video
        $name   = [System.IO.Path]::GetFileNameWithoutExtension($video)
        $output = Join-Path $folder "$name.mp4"

        # An MP4 can't be written over itself, so give an MP4 input's copy a different name.
        if ($output -eq $video) {
            $output = Join-Path $folder "$name-converted.mp4"
        }

        $go = $true
        if (Test-Path -LiteralPath $output) {
            $answer = Read-Host "$output already exists. Overwrite it? (y/n)"
            if ($answer -notmatch '^\s*y') {
                Write-Host "Skipped." -ForegroundColor Yellow
                $go = $false
            }
        }

        if ($go) {
            # If the video is already H.264 (8-bit 4:2:0) and the audio is AAC/MP3 or absent,
            # just repackage it: seconds, no quality loss. Otherwise re-encode to H.264 + AAC.
            $vcodec = Get-StreamInfo $video "v:0" "codec_name"
            $pixfmt = Get-StreamInfo $video "v:0" "pix_fmt"
            $acodec = Get-StreamInfo $video "a:0" "codec_name"

            if (-not $vcodec) {
                Write-Host "No video stream found in that file." -ForegroundColor Red
            }
            else {
                $canCopy = ($vcodec -eq "h264") -and ($pixfmt -eq "yuv420p") -and
                           (($acodec -eq "") -or ($acodec -eq "aac") -or ($acodec -eq "mp3"))

                if ($canCopy) {
                    Write-Host "Already H.264. Repackaging without re-encoding..." -ForegroundColor Cyan
                    $codecArgs = @("-c", "copy")
                }
                else {
                    Write-Host "Re-encoding ($vcodec / $(if ($acodec) { $acodec } else { 'no audio' })) to H.264 + AAC. This can take a while..." -ForegroundColor Cyan
                    $codecArgs = @("-c:v", "libx264", "-crf", "20", "-preset", "medium",
                                   "-pix_fmt", "yuv420p", "-c:a", "aac", "-b:a", "192k")
                }

                ffmpeg -hide_banner -loglevel error -stats -y `
                    -i "$video" `
                    -map 0:v:0 -map "0:a:0?" `
                    @codecArgs `
                    -movflags +faststart `
                    "$output"

                if ($LASTEXITCODE -eq 0) {
                    Write-Host "Saved: $output" -ForegroundColor Green
                }
                else {
                    Write-Host "FFmpeg failed to convert $video" -ForegroundColor Red
                }
            }
        }
    }

    Write-Host ""
    $again = Read-Host "Convert another video? (y/n)"
} while ($again -match '^\s*y')

Write-Host "Done."
```

---

## 17. Things to Remember

- **Copy when you can, re-encode when you must.** `-c copy` is instant and lossless; any filter forces a re-encode.
- **Test on 30 seconds first** (`-t 30`) before a long encode.
- **Option position matters.** Before `-i` = input option; after = output option.
- `-pix_fmt yuv420p` + `-movflags +faststart` fixes most "won't play" complaints.
- `-2`, not `-1`, in `scale=`.
- Press `q` to stop an encode, not Ctrl+C.
- FFmpeg talks on stderr: `2> log.txt`, not `> log.txt`.
- Full docs: [ffmpeg.org/ffmpeg.html](https://ffmpeg.org/ffmpeg.html) · [filters](https://ffmpeg.org/ffmpeg-filters.html) · [H.264 encoding guide](https://trac.ffmpeg.org/wiki/Encode/H.264)
