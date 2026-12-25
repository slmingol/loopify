<p align="center">
  <img src="assets/banner.svg" alt="loopify: turn any short clip into a 10-hour loop" width="100%">
</p>

# loopify

`loopify` loops a short video to a target length. The default length is 10 hours.
The source can be a YouTube URL or a local file. The tool is one Bash script.

## Features

- Takes a YouTube URL or a local video file.
- Sets the target length in hours. Decimals work (`-d 0.5` is 30 minutes).
- Uses stream copy by default. A 10-hour loop of a 4-second clip builds in seconds.
- Offers re-encode mode (`-r`) for a clean seam between repeats.
- Names the output file from the video title.
- Deletes its temporary download when it finishes.
- Ships a Dockerfile and Compose file, so you can run it with no local tools.

## Requirements

| Tool | Needed for | Install (macOS) |
|---|---|---|
| `ffmpeg` and `ffprobe` | always | `brew install ffmpeg` |
| `yt-dlp` | URL sources only | `brew install yt-dlp` |
| Bash 3.2 or later, `awk` | always | included in macOS |

## Install

1. Clone the repository:
   ```bash
   git clone git@github.com:slmingol/loopify.git
   ```
2. Link the script into a directory on your `PATH`:
   ```bash
   ln -s "$PWD/loopify/loopify" ~/.local/bin/loopify
   ```

## Run with Docker (no local install)

The image bundles `ffmpeg`, `yt-dlp`, a JavaScript runtime (`deno`, which yt-dlp needs
for YouTube), and the script. You need only Docker or Podman.

1. Build the image:
   ```bash
   docker build -t loopify .
   ```
2. Run it. Output files appear in the directory you mount at `/out`:
   ```bash
   mkdir -p out
   docker run --rm -v "$PWD/out:/out" loopify -d 10 "https://www.youtube.com/watch?v=qIVgJ8wWElE"
   ```
3. To loop a local file, mount its folder at `/in` and pass the path inside the container:
   ```bash
   docker run --rm -v "$PWD/out:/out" -v "$PWD/clips:/in:ro" loopify -d 10 /in/clip.mp4
   ```

With Compose, `./out` holds output and `./in` holds local clips:

```bash
mkdir -p out in
docker compose run --rm loopify -d 10 "https://www.youtube.com/watch?v=qIVgJ8wWElE"
```

The container accepts the same options as the script (see Usage). `podman` works
with the same commands. YouTube changes often and breaks old yt-dlp versions.
Rebuild with `docker build --no-cache -t loopify .` to get the latest yt-dlp.

## Usage

```
loopify [-d HOURS] [-o OUT.mp4] [-r] SOURCE
```

| Option | Meaning | Default |
|---|---|---|
| `-d HOURS` | Target length in hours. Decimals allowed. | `10` |
| `-o OUT` | Output file path. | `<title>_<hours>h.mp4` in the current directory |
| `-r` | Re-encode to h264 and aac for a clean seam. | off (stream copy) |
| `SOURCE` | YouTube URL or local file path. | required |

### Examples

Loop a YouTube video for 10 hours:

```bash
loopify "https://www.youtube.com/watch?v=qIVgJ8wWElE"
```

Loop a local file for 2.5 hours and name the output:

```bash
loopify -d 2.5 -o rain_2h30.mp4 rain.mp4
```

Loop with re-encode for a clean seam:

```bash
loopify -r -d 10 clip.mp4
```

## How it works

1. If `SOURCE` is a URL, `yt-dlp` downloads the video (up to 1080p, mp4) to a temporary directory.
2. `ffprobe` reads the clip length.
3. The script computes how many extra repeats reach the target length.
4. `ffmpeg` runs with `-stream_loop N` and cuts the result at the target length with `-t`.
5. The script removes the temporary directory.

## Stream copy or re-encode

| | Stream copy (default) | Re-encode (`-r`) |
|---|---|---|
| Speed | Seconds | Minutes to hours |
| CPU use | Very low | High |
| Seam between repeats | May show a small audio or video glitch | Clean |
| Output size | Source bitrate times 10 hours | Set by CRF 23 |

Use stream copy first. Use `-r` if you hear or see a glitch at the seam.

## Output size

Size grows with the source bitrate. One test used a 4.2-second, 640x480 clip of 309 KB.
The 10-hour output was 2.5 GB. Check free disk space before you build long loops
from high-bitrate sources.

## Limits

- Playback of the 10-hour file in every player is not verified. One test checked the
  file length with `ffprobe`: 36000.04 seconds.
- Re-encode mode (`-r`) is not tested.
- The Docker image is tested with Podman on an Apple silicon Mac, for one local file and
  one URL. Docker itself and `compose.yaml` are not tested.
- The tool does not trim, crossfade, or reverse the clip.
- Respect the copyright and terms of service of the content you download.

## License

MIT. See [LICENSE](LICENSE).
