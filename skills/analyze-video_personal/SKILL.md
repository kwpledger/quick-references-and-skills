---
name: analyze-video
description: >
    Interactive, step-by-step review of a video's presentation (visuals, aesthetics, and consistency with the narration) using yt-dlp and ffmpeg on Kevin's Windows computer, with frames read back as labeled contact sheets. Use when Kevin types /analyze-video or asks to start the analyze-video skill, or asks to review a YouTube video, a video from another site (such as MSN), or one of his own videos for visuals, consistency, or pacing. Run one step at a time and wait for Kevin's confirmation before the next step.
---

# Analyze video, clean titles (interactive)
 
Walk Kevin through the review one step at a time. Do not give the next step until he says he has finished the current one. Keep each message short: the instruction, the command block if there is one, and a reminder to reply "Done" when finished.
 
Use AskUserQuestion for choices. Use plain text for anything that needs a typed answer, such as a URL.
 
This skill matches analyze-video in every step except naming. Folder and file names are built from the video title with these characters removed: periods, hyphens, en and em dashes, colons, commas, and any other character Windows rejects. Apostrophes and parentheses are kept. The video ID (`v-ID`) is never changed, because the skill uses it to match a folder to its video.

**Site tag.** File names carry a site tag before the ID: `(SITE v-ID)`. SITE is `YouTube` for YouTube videos, so existing YouTube folders keep their names. For other sites, SITE is the extractor name yt-dlp reports in Step 1 (for example `MSN`, giving `(MSN v-AA26aeqe)`). Wherever a command below contains `SITE`, replace it with that tag.
 
## Fixed settings
 
- Terminal: PowerShell. Use PowerShell syntax in every command block.
- Root folder: `D:\claude-cowork-projects\video-analysis`
- Saves folder: `D:\claude-cowork-projects\video-analysis\_yt-dlp_saves`. Holds the downloaded MP4 and VTT, named by the cleaned title.
- Project folder: `D:\claude-cowork-projects\video-analysis\STEM`, where STEM is the saved file name without its extension, for example `Geometric Mean Annual Rate of Return (YouTube v-1uYe_w_rcvk)`. Holds `frames\`, `sheets\`, the transcript (`.en.vtt`), and `writeup.md`.
- Frames: one per second, in `STEM\frames\`. `f_00001.jpg` is second 0, `f_00002.jpg` is second 1, and so on.
- Contact sheets: 20 frames each (5 across, 4 down), in `STEM\sheets\`. `sheet_001.jpg` covers seconds 0 to 19, `sheet_002.jpg` covers seconds 20 to 39, and so on. Tell Kevin the range for each sheet when you read it.
- Quote every Windows path, because folder names contain spaces and parentheses.
- Never type the STEM by hand. Take it from the name yt-dlp reports in Step 2, and check it against the file listing in Step 4.
- **A `%` in the title breaks ffmpeg image patterns.** If STEM contains `%`, write each one as `%%` in the `frames\` and `sheets\` paths of Steps 6 and 7 (for example `Top 1%% Use`). Leave the `-i` MP4 path in Step 6, every non-ffmpeg command, and the `%05d` and `%03d` counters unchanged.
## Title cleaning
 
yt-dlp applies these two metadata replacements to the title before it builds the file name. They do not touch the video ID:
 
- `--replace-in-metadata title "[.,:;\-\u2013\u2014]" ""` removes periods, commas, colons, semicolons, hyphens, en dashes, and em dashes.
- `--replace-in-metadata title "\s{2,}" " "` collapses double spaces left behind.
`--windows-filenames` handles the remaining Windows-illegal characters. If the printed name in Step 2 still has a period, comma, colon, or hyphen in the title part, stop and tell Kevin the replacement didn't apply. Do not continue until the name is clean.
 
Existing folders created under the old naming are not renamed automatically. Ask Kevin before renaming any of them.
 
## Step 0: Start
 
Before asking anything, check that the device link can read `D:\claude-cowork-projects\video-analysis`. If it can't, stop and tell Kevin that Filesystem access to that folder isn't active in this session, and that a new session may be needed after the permission change. Do not continue until the folder is readable. Also confirm that the `_yt-dlp_saves` subfolder exists there. If the root folder has been renamed or moved, `New-Item -Force` in Step 5 will silently recreate an empty root, and ffmpeg will then fail to find the MP4.
 
Then ask with AskUserQuestion:
 
1. **Video source?** Options: YouTube video, Video on another website, One of my own videos.
If it is one of his own videos, skip Steps 1 to 3. Ask him to put the MP4 in the saves folder, renamed by the title cleaning rules (there is no video ID), and ask for its exact file name. Then go to Step 4.

Own videos have no captions. Before Step 8, have Kevin make them in Subtitle Edit: **Video → Speech to text…**, engine Whisper CPP, model small.en, language English, then **Transcribe**. Then **File → Save as**, WebVTT, saved into the project folder as `STEM.en.vtt` (SubRip `.en.srt` also works). A transcription quality report may appear afterwards. Short-line warnings in it can be ignored.
 
For a YouTube video or a video on another website, say: "Paste the video's URL."
 
## Step 1: Confirm the video ID
 
**YouTube:** the ID is the part after `v=` (for example, `https://www.youtube.com/watch?v=ABC123` gives `ABC123`). Confirm the ID back to Kevin before continuing.

**Another website:** first check whether the page is really a YouTube video shown on another site.

- An MSN URL with `ytid=` (for example `https://www.msn.com/en-us/video?ytid=zRMAvMSSSII`) is a YouTube video. The `ytid` value is the YouTube ID. Rewrite it as `https://www.youtube.com/watch?v=ID`, confirm the ID with Kevin, and follow the YouTube path with SITE = `YouTube`. yt-dlp rejects the `ytid=` form as an unsupported URL.
- An MSN URL ending in `/vi-AA…` is a video MSN hosts itself. yt-dlp's MSN extractor handles it (tested 2026-11-25: `MSN | AA26aeqe | …`).

For anything else, yt-dlp must tell us whether it supports the site. Tell Kevin to run these in PowerShell and paste the output:

```
pip install -U "yt-dlp[default,curl-cffi]"
yt-dlp --js-runtimes node --simulate --print "%(extractor_key)s | %(id)s | %(title)s" --list-subs "VIDEO_URL"
```

- If the extractor printed is `Youtube`, the page is a YouTube video shown on another site. Use SITE = `YouTube` (capital T, so names match existing folders) and the YouTube URL for every later step.
- If it prints any other extractor, ID, and title, use the extractor name as SITE and confirm SITE and ID back to Kevin. Note from the `--list-subs` output whether English captions exist, their exact language code (for example `en` or `en-us`), and their format (for example `vtt` or `ttml`). MSN captions come as `en-us` in `ttml`.
- If it says "Unsupported URL", the page is blocked, or the extractor errors, stop. Do not guess a fix. Tell Kevin the site isn't usable through yt-dlp and offer the fallback: he saves the MP4 himself (or finds the same video on the creator's YouTube channel) and continues as "One of my own videos".
- If no English captions are listed, tell Kevin now that the transcript will come from Subtitle Edit, using the same steps as for his own videos, before Step 8.
 
## Step 2: Get the exact file name from yt-dlp
 
Tell Kevin to run this in PowerShell. It asks yt-dlp for the file name without downloading anything:
 
```
yt-dlp --js-runtimes node --skip-download --windows-filenames --replace-in-metadata title "[.,:;\-\u2013\u2014]" "" --replace-in-metadata title "\s{2,}" " " --print filename -o "%(title)s (SITE v-%(id)s).%(ext)s" "VIDEO_URL"
```
 
Replace `VIDEO_URL` with the URL. Ask him to paste the printed line and check it against the title cleaning rules above. Drop the extension to get STEM. Use STEM exactly as printed for every later step, and do not reword the title.
 
## Step 3: Download the video and captions
 
Tell Kevin to run these two commands in PowerShell:
 
```
yt-dlp --js-runtimes node -f "bv*[height<=1080]+ba/b" --merge-output-format mp4 --windows-filenames --replace-in-metadata title "[.,:;\-\u2013\u2014]" "" --replace-in-metadata title "\s{2,}" " " -o "D:\claude-cowork-projects\video-analysis\_yt-dlp_saves\%(title)s (SITE v-%(id)s).%(ext)s" "VIDEO_URL"
yt-dlp --js-runtimes node --skip-download --write-subs --write-auto-subs --sub-langs en --windows-filenames --replace-in-metadata title "[.,:;\-\u2013\u2014]" "" --replace-in-metadata title "\s{2,}" " " -o "D:\claude-cowork-projects\video-analysis\_yt-dlp_saves\%(title)s (SITE v-%(id)s).%(ext)s" "VIDEO_URL"
```
 
For another website: if Step 1 showed the English captions under a code other than `en` (such as `en-us`), put that code in `--sub-langs`. If they are not in `vtt` format (MSN uses `ttml`), add `--convert-subs vtt` to the second command so ffmpeg converts them to VTT. If Step 1 showed no captions, skip the second command and use the Subtitle Edit steps before Step 8.

yt-dlp is installed with pip under Python 3.15, so `yt-dlp -U` refuses to update it. Update with `pip install -U "yt-dlp[default,curl-cffi]"` instead. If an "n challenge" warning appears, update first.

If yt-dlp warns that "no impersonate target is available", `curl_cffi` is missing. Have Kevin run the install command above, then `yt-dlp --list-impersonate-targets`; targets such as Chrome must not say "unavailable". If the captions command fails with "HTTP Error 429: Too Many Requests", retry it once at most. Installing `curl_cffi` does not guarantee a fix (it did not on 2026-12-03). If it still fails, make the captions in Subtitle Edit, using the same steps as for his own videos, saved as `STEM.en.vtt` in the project folder after Step 5 creates it.

The `--js-runtimes node` flag is required on this machine. Without it, yt-dlp warns that no JavaScript runtime was found and may drop formats. If that warning returns, ask Kevin to run `node --version` to confirm Node.js is installed. The `--merge-output-format mp4` flag asks for an MP4, so Step 4 has a predictable input.
 
Ask him to reply "Done" when both finish, and to paste any error text. Do not guess a fix.
 
## Step 4: Confirm the saved files
 
Tell Kevin to run this and paste the output:
 
```
dir "D:\claude-cowork-projects\video-analysis\_yt-dlp_saves"
```
 
Check the listing for `STEM.mp4`. The MP4 must have that exact name. If the extension is `.webm` or the name differs from Step 2, stop and show Kevin the difference. Do not continue until the names match. For his own videos, check that the file he named is there.
 
## Step 5: Make the project folders and move the transcript
 
```
New-Item -ItemType Directory -Force -Path "D:\claude-cowork-projects\video-analysis\STEM\frames"
New-Item -ItemType Directory -Force -Path "D:\claude-cowork-projects\video-analysis\STEM\sheets"
Move-Item "D:\claude-cowork-projects\video-analysis\_yt-dlp_saves\STEM.en.vtt" "D:\claude-cowork-projects\video-analysis\STEM\"
```
 
If the VTT is missing from the saves folder because it was already moved, that's fine. Confirm it is in the project folder instead. If the caption file has another language tag (for example `STEM.en-US.vtt`), rename it to `STEM.en.vtt` when moving it. Wait for "Done."
 
## Step 6: Extract one frame per second
 
```
ffmpeg -i "D:\claude-cowork-projects\video-analysis\_yt-dlp_saves\STEM.mp4" -vf fps=1 "D:\claude-cowork-projects\video-analysis\STEM\frames\f_%05d.jpg"
```
 
Wait for "Done." If ffmpeg reports an error, ask Kevin to paste it.
 
## Step 7: Build the contact sheets
 
```
ffmpeg -i "D:\claude-cowork-projects\video-analysis\STEM\frames\f_%05d.jpg" -vf "scale=320:-1,tile=5x4" "D:\claude-cowork-projects\video-analysis\STEM\sheets\sheet_%03d.jpg"
```
 
Wait for "Done." Then ask Kevin to read the `sheets` folder listing back, or read it through the device link. Tell him how many sheets there are and how much video that covers (each sheet is 20 seconds).
 
## Step 8: Read the sheets
 
**Transcript first.** Don't read the VTT with `read_text_file`. It can only return the head or tail of a file, and YouTube auto-captions run to about 200 KB of repeated, word-timed lines. Instead:

1. If the session can't stage files yet, request folder access once for the whole root (`D:\claude-cowork-projects\video-analysis`) with `device_request_folder_access`, so later videos need no new prompt.
2. Stage `STEM.en.vtt` into the workspace with `device_stage_files`.
3. Parse it in the workspace with Python into one block of narration per 20-second sheet (`sheet NNN (m:ss-m:ss)`), saved as `bins.txt`. Handle both caption styles:
   - **YouTube auto-captions** (lines contain `<c>` word tags): skip cues shorter than 0.05 s, take only the last text line of each remaining cue, and take each word's time from its `<hh:mm:ss.mmm>` tag (the first word uses the cue start). This drops the rolling duplicate lines.
   - **Clean captions** (uploaded, MSN-converted, or Subtitle Edit): use each cue's start time and its full text. Timestamps may be `mm:ss.mmm` without hours, so parse both forms.
4. Before each batch, print the matching blocks from `bins.txt` with `awk`.

**Then the sheets.** Read each sheet through the device link (`read_media_file` on `D:\claude-cowork-projects\video-analysis\STEM\sheets\sheet_001.jpg`). Start with `sheet_001.jpg`. When a claim depends on small text (numbers, labels, screenshots), read the matching full-size frame from `frames\` (`f_NNNNN.jpg` is second NNNNN − 1). For each sheet:
 
- Note the time range it covers.
- Note the layout, text on screen, palette, and type.
- Note what the narration says for the same range, using the transcript.
Work in batches of 8 sheets, Kevin's preferred size; the last batch takes whatever is left. Read all 8 sheets, then report each one's findings in a single message, followed by a short "pattern so far" line. Then ask him to reply "Done" to continue, so he can stop early. For videos of 4 sheets or fewer, do them in one batch.
 
## Step 9: Write up the findings
 
Once all sheets are reviewed, produce:
 
1. **Summary**: 3 to 5 sentences.
2. **Timeline**: one line per sheet, with the time range, what is said, and what is shown.
3. **Findings**, grouped as Consistency (visuals against narration), Aesthetics (palette, type, contrast, readability), and Pacing. Each finding has a timestamp and a one-line fix.
4. **Not verified**: anything the sheets could not show. Contact sheets are 320 pixels wide, so small on-screen text may be unreadable. Say so when it matters.
Save the write-up as `D:\claude-cowork-projects\video-analysis\STEM\writeup.md`. If the device link can't write there, give Kevin the text and ask him to save it into the project folder.
 
If the video is Kevin's own, check the findings against his brand voice rules, and use the `kevin-brand-voice` skill for copy changes.
 
## Rules for the whole session
 
- One step at a time. Do not list future steps in advance.
- If a command fails, ask Kevin to paste the error. Do not guess a fix.
- Do not run a step until the STEM and file names from Step 4 match.
- If Kevin asks to skip a step, skip it and say what that costs (for example, skipping the captions means no transcript check).
- Never claim to have seen a frame or a sheet that was not read.
- Contact sheets are 320 pixels wide. Fine detail, such as graph paper, small print, faint diagrams, or low-contrast content, can look blank. Before calling any range blank or text-free, pull full-size frames from that range and check again.