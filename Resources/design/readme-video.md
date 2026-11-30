# OFF-26: brag video in the README

Next action: Jim checks the README diff, runs `git rm` on the 3 retired images, and commits (plain push).

## Files (Resources/readme/)
| File | What | Size |
|---|---|---|
| `notch-demo.gif` | Hero, 1280×720, 15 fps, 149 frames, about 10 s, loops forever, no sound | 2.7 MB |
| `notch-demo.mp4` | Copy of brag-output/brag.mp4, 1920×1080, 30 fps, with music | 1.18 MB |
| `notch-demo-poster.jpg` | Copy of brag.jpg: Home panel + "made useful." (for a social preview or a static fallback) | 141 KB |

- GIF notes: frame 0 of the MP4 is the poster thumbnail, so the GIF skips it. The last 0.4 s crossfades into the first frame, which gives a clean loop. A custom median-cut palette with ordered dither keeps the gradient smooth (ImageIO's own quantizer banded it). There is still faint banding, and it is already in the MP4.
- Tool: `oscar/mock/mp4gif.swift <mp4> <gif> 1280 15 0.4 12`. It must run outside the sandbox, because the video decoder is blocked inside it.

## Keep, replace, remove
| README item | Decision | Why |
|---|---|---|
| `banner-dark.png` (top) | **Replaced** by the GIF, linked to the MP4 | The video's hook and reveal are the banner, in motion, with the same tagline |
| `closed-open-dark.png` | **Removed** | The video's first 4 s show exactly closed → open |
| `feature-clipboard-dark.png` (static) | **Removed** | The hero and the clipboard GIF above it both show the same five-card strip |
| `live-dark.gif` | Keep | It is a close-up of the bars following the audio; in the video the bars are tiny |
| `feature-widgets-dark.png` | Keep | Calendar, Clock and Weather never appear in the video |
| `feature-office-dark.png` | Keep | It is on screen for 1.5 s in the video; the still is where the text's details (pet, badge, limits) can be read |
| `feature-shelf-dark.png` | Keep | It shows the hover X and AirDrop that the text describes; it is on screen for about 0.7 s in the video |
| `feature-clipboard-dark.gif` | Keep | It shows the copy, the Copied state and the move to the front; the video shows only the strip |
| `feature-settings-dark.png` | Keep | Settings are not in the video |

README edits (done, uncommitted):
1. Line 1 is the GIF wrapped in a link to the MP4, with new alt text.
2. A "Watch with sound" link is added to the nav row.
3. The `closed-open` and static clipboard `<img>` tags are deleted.

Files to `git rm`: `banner-dark.png`, `closed-open-dark.png` and `feature-clipboard-dark.png`. Nothing else uses them; I checked with grep.

## Later (b): inline player
If the human drags `notch-demo.mp4` into a GitHub web edit of README.md, GitHub inserts a bare `https://github.com/user-attachments/assets/<id>` line, which plays inline.
1. Replace line 1 (the `<a><img></a>`) with that URL on its own line.
2. Keep the "Watch with sound" link pointing at the committed MP4 as a fallback, or point it at the same URL.

The GIF can stay in the repo for the social preview or be removed.

## Note
The video, GIF and poster show the real Verve album cover (Urban Hymns), as the old banner did. There is no new exposure, but it is the human's call if the repo should use only sample art.
