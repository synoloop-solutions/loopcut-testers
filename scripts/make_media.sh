#!/usr/bin/env bash
# Sample clips for an app that edits video (LoopCut): the testers' phones start with them
# in the gallery. Built once per run on Ubuntu from media/talk.wav (a synthetic voice, made
# with Windows text to speech), so no video files live in the repo.
#   loopcut-talk.mp4    portrait, the voice with pauses, a filler word, money and "never"
#   loopcut-silent.mp4  portrait, no sound track at all ("no sound" message check)
#   loopcut-broll.mp4   landscape, a quiet tone
set -euo pipefail
sudo apt-get install -y -qq ffmpeg >/dev/null 2>&1 || { sudo apt-get update -qq && sudo apt-get install -y -qq ffmpeg >/dev/null; }
mkdir -p sample-media
len=$(ffprobe -v error -show_entries format=duration -of csv=p=0 media/talk.wav)
ffmpeg -y -loglevel error -f lavfi -i "testsrc2=size=1080x1920:rate=30" -i media/talk.wav -t "$len" \
  -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 30 -c:a aac -b:a 128k -shortest sample-media/loopcut-talk.mp4
ffmpeg -y -loglevel error -f lavfi -i "smptebars=size=1080x1920:rate=30" -t 6 \
  -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 30 -an sample-media/loopcut-silent.mp4
ffmpeg -y -loglevel error -f lavfi -i "mandelbrot=size=1920x1080:rate=30" -f lavfi -i "sine=frequency=440:sample_rate=44100" -t 6 \
  -c:v libx264 -pix_fmt yuv420p -preset veryfast -crf 30 -af volume=0.1 -c:a aac -b:a 96k sample-media/loopcut-broll.mp4
ls -la sample-media
