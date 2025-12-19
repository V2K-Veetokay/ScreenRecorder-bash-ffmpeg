#!/bin/bash
set -eu

#=== CONFIGURABLE ===
RESOLUTION="1280x720"
FRAMERATE="30"
OFFSET="+43,24"
FILENAME="rec_$(date +%Y%m%d-%H%M%S).mkv"

#--- VIDEO ---
VIDEO_CODEC="libx264"
VIDEO_PRESET="veryfast"
CRF="15"

#--- AUDIO ---
AUDIO_CODEC="aac"
AUDIO_BITRATE="192k"
NOISE_FLOOR="-25"

#--- TOGGLES ---
USE_SYSTEM_AUDIO=true
USE_MIC_AUDIO=true

#=== Detect sources ===
SYSTEM_AUDIO=""
MIC_AUDIO=""
INPUTS=()
FILTER_COMPLEX=""
MAP_OPTIONS=()

if $USE_SYSTEM_AUDIO; then
  SYSTEM_AUDIO=$(pactl list short sources | grep monitor | awk '{print $2}' | head -n1)
  if [[ -z "$SYSTEM_AUDIO" ]]; then
    echo "System audio not found"
    exit 1
  fi
  echo "System audio source: $SYSTEM_AUDIO"
  INPUTS+=(-f pulse -i "$SYSTEM_AUDIO")
fi

if $USE_MIC_AUDIO; then
  MIC_AUDIO=$(pactl list short sources | grep -i input | awk '{print $2}' | head -n1)
  if [[ -z "$MIC_AUDIO" ]]; then
    echo "Mic not found"
    exit 1
  fi
  echo "Mic source: $MIC_AUDIO"
  INPUTS+=(-f pulse -i "$MIC_AUDIO")
fi

#=== Build ffmpeg command ===
CMD=(ffmpeg -f x11grab -s "$RESOLUTION" -r "$FRAMERATE" -i ":0.0$OFFSET")

# Add audio inputs
CMD+=("${INPUTS[@]}")

# Build filter_complex and map
if $USE_SYSTEM_AUDIO && $USE_MIC_AUDIO; then
  FILTER_COMPLEX="[1:a]afftdn=nf=${NOISE_FLOOR}[mic];[mic][2:a]amix=inputs=2[a]"
  CMD+=(
    -filter_complex "$FILTER_COMPLEX"
    -map 0:v
    -map "[a]"
  )
elif $USE_MIC_AUDIO; then
  FILTER_COMPLEX="[1:a]afftdn=nf=${NOISE_FLOOR}[a]"
  CMD+=(
    -filter_complex "$FILTER_COMPLEX"
    -map 0:v
    -map "[a]"
  )
elif $USE_SYSTEM_AUDIO; then
  CMD+=(
    -map 0:v
    -map 1:a
  )
else
  CMD+=(-an)
fi

# Video encoding
CMD+=(
  -c:v "$VIDEO_CODEC"
  -preset "$VIDEO_PRESET"
  -crf "$CRF"
  -b:v 0
)

# Audio encoding
if $USE_SYSTEM_AUDIO || $USE_MIC_AUDIO; then
  CMD+=(
    -c:a "$AUDIO_CODEC"
    -b:a "$AUDIO_BITRATE"
  )
fi

# Output
CMD+=("$FILENAME")

#=== Execute ===
"${CMD[@]}"
