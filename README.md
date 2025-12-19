## Overview  

The script records a portion of the screen (or the whole screen) with **ffmpeg**, combining video and optional audio sources. All parameters are defined at the top of the script, making it easy to tweak without digging into the command line.

---

## Configuration Details  

| Section | Variable | Purpose | Typical values / tips |
|---------|----------|---------|-----------------------|
| **Video** | `RESOLUTION` | Output video size | `"1920x1080"` for full‑HD, `"1280x720"` for HD, `"640x480"` for low‑res |
| | `FRAMERATE` | Frames per second | `"30"` is smooth; `"60"` for high‑motion content (needs more CPU) |
| | `OFFSET` | Top‑left corner of the capture area (relative to the screen) | `"+0,0"` starts at the screen origin; `"+100,50"` shifts right/down |
| | `VIDEO_CODEC` | ffmpeg video encoder | `"libx264"` (H.264) – widely compatible; `"libx265"` (HEVC) – better compression but slower |
| | `VIDEO_PRESET` | Encoder speed/quality trade‑off | `"ultrafast"` → low CPU, larger files; `"veryfast"` (default) is a good balance; `"slow"` → best compression |
| | `CRF` | Constant Rate Factor (quality) | `15` = high quality, `23` = default, higher numbers → lower quality, smaller files |
| **Audio** | `AUDIO_CODEC` | Audio encoder | `"aac"` (default), `"opus"` for WebM, `"mp3"` for legacy |
| | `AUDIO_BITRATE` | Target bitrate | `"192k"` (good quality), `"128k"` (smaller files) |
| | `NOISE_FLOOR` | Audio filter threshold (dB) | `"-25"` removes background hiss; adjust lower for quieter environments |
| **Toggles** | `USE_SYSTEM_AUDIO` | Capture system sound (e.g., speakers) | `true` / `false` |
| | `USE_MIC_AUDIO` | Capture microphone | `true` / `false` |
| **Output** | `FILENAME` | Generated file name | Uses timestamp; change extension (`.mp4`, `.mkv`, `.webm`) as needed |

---

## How to Use the Script  

1. **Install ffmpeg** (if not already present)  
   ```bash
   # Debian/Ubuntu
   sudo apt-get install ffmpeg
   # macOS (Homebrew)
   brew install ffmpeg
   ```

2. **Edit the configuration** at the top of the script to match your needs (resolution, audio sources, etc.).

3. **Run the script**  
   ```bash
   ./record_screen.sh
   ```
   The script will start recording immediately. Press `q` in the terminal to stop.

4. **Find the output** in the same directory, named like `rec_20251219-143210.mkv`.

---

## Optional User‑Guide Sections  

### A. Selecting Audio Sources  

- **System audio only**  
  ```bash
  USE_SYSTEM_AUDIO=true
  USE_MIC_AUDIO=false
  ```
- **Microphone only**  
  ```bash
  USE_SYSTEM_AUDIO=false
  USE_MIC_AUDIO=true
  ```
- **Both** (mixes them) – default setting.

If your OS requires a virtual audio device (e.g., **Blackhole** on macOS or **PulseAudio loopback** on Linux), install it and set the appropriate `-f` input in the script (the script can be extended with a `AUDIO_INPUT` variable).

### B. Changing the Output Container  

- **MKV** (default) – supports most codecs, good for editing.  
- **MP4** – more universally playable. Change the filename extension and, if needed, adjust codec compatibility:  
  ```bash
  FILENAME="rec_$(date +%Y%m%d-%H%M%S).mp4"
  VIDEO_CODEC="libx264"
  AUDIO_CODEC="aac"
  ```

### C. Adjusting Quality vs. File Size  

| Goal | Suggested Settings |
|------|--------------------|
| Highest visual quality | `CRF=12`, `VIDEO_PRESET=slow` |
| Small files for quick sharing | `CRF=23`, `VIDEO_PRESET=ultrafast` |
| Balanced (default) | `CRF=15`, `VIDEO_PRESET=veryfast` |

### D. Recording a Specific Window  

1. Determine window coordinates (e.g., using `xwininfo` on Linux).  
2. Set `RESOLUTION` to the window size and `OFFSET` to its top‑left corner.  
   ```bash
   RESOLUTION="1024x768"
   OFFSET="+200,150"
   ```

---

## Quick Reference Cheat‑Sheet  

```bash
# Basic run (default config)
./record_screen.sh

# High‑speed, low‑quality (e.g., for quick demos)
RESOLUTION="1280x720"
FRAMERATE="30"
VIDEO_PRESET="ultrafast"
CRF="23"
AUDIO_BITRATE="128k"
```

Feel free to copy‑paste the sections you need into your own README or documentation.
