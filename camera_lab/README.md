# Camera Lab

A small standalone Flutter app for testing EZVIZ cameras (e.g. CS-H7c, dual lens)
before the camera feature goes into the INDO app. It talks straight to the
[EZVIZ Open Platform](https://open.ezvizlife.com) HTTP API.

What it does:

- Sign in with an **INDO administrator** account (same as the INDO app, via api.indo.uz).
- EZVIZ AppKey/AppSecret are saved **on the INDO server** (encrypted), entered once under ⋯ → EZVIZ keys.
- List the account's cameras with online status.
- Add a camera by **serial number + 6-letter verification code** (from the label), rename, remove.
- Live view, HD / Smooth quality, lens (channel) switch for dual-lens cameras, mute.
- Pan / tilt: press-and-hold pad, 8 directions, 3 speeds.
- Snapshot, copy HLS / FLV / RTMP / ezopen links (to test in VLC), video encryption on/off.
- **API log**: every server call with its result / EZVIZ code (secrets masked).

## Run

```bash
cd camera_lab
flutter run -d macos     # or an iPhone / Android device, or -d chrome
```

Video plays through media_kit (mpv/FFmpeg): EZVIZ cameras stream H.265 in MPEG-TS,
which Apple's AVPlayer cannot decode, and the API must be asked for it with
`supportH265=1` (otherwise the cloud sends a Chinese "codec is not H264" placeholder).
The first frame takes 15–30 s while the EZVIZ cloud starts pulling the stream.

On the web (https://camera.indo.uz) the API is called straight from the browser (EZVIZ
allows CORS) and video plays in EZVIZ's own EZUIKit player (`web/ezviz_player.js`,
loaded from unpkg), which decodes H.265 in the browser. ezopen URLs for international
accounts use the `open.ezviz.com` host. Deployed with Coolify from `camera_lab/Dockerfile`.

## Setup

1. Sign in at https://open.ezvizlife.com with the EZVIZ account that owns the cameras
   (or that should own them), create an application, copy AppKey + AppSecret.
2. Sign in to Camera Lab as an INDO admin. On first use it asks for the EZVIZ keys; the server
   checks them with EZVIZ and stores them. Change them later under ⋯ → EZVIZ keys.
3. Cameras already added in the EZVIZ phone app under that account show up right away.
   New ones: *Add camera* → serial + verification code. A camera bound to another
   account (error 20013) must be removed there first.
4. Error 60019 means video encryption is on: turn it off from the camera's ⋯ menu.

Local API: `flutter run -d chrome --dart-define=API_BASE_URL=http://127.0.0.1:8000`.

## Going to production (INDO)

The server side is already the production shape: keys and the EZVIZ token stay in the Laravel
API (`CameraController`, `EzvizClient`), clients get short-lived stream URLs. What's left for
INDO: link cameras to projects (obyektlar) and open them to owners/foremen through `ProjectPolicy`.
