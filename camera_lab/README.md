# Camera Lab

A small standalone Flutter app for testing EZVIZ cameras (e.g. CS-H7c, dual lens)
before the camera feature goes into the INDO app. It talks straight to the
[EZVIZ Open Platform](https://open.ezvizlife.com) HTTP API.

What it does:

- Connect with an EZVIZ Open Platform **AppKey + AppSecret** (region auto-detected).
- List the account's cameras with online status.
- Add a camera by **serial number + 6-letter verification code** (from the label), rename, remove.
- Live view over HLS, HD / Smooth quality, lens (channel) switch for dual-lens cameras, mute.
- Pan / tilt: press-and-hold pad, 8 directions, 3 speeds.
- Snapshot, copy HLS / FLV / RTMP / ezopen links (to test in VLC), video encryption on/off.
- **API log**: every call with its EZVIZ result code (secrets masked).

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
2. Open the app, leave region on *Global*, paste the keys, Connect.
3. Cameras already added in the EZVIZ phone app under that account show up right away.
   New ones: *Add camera* → serial + verification code. A camera bound to another
   account (error 20013) must be removed there first.
4. If video does not play with error 60019, the camera's video encryption is on:
   enter the verification code (menu → *Verification code…*) or turn encryption off.

Keys and verification codes are stored only on the device (SharedPreferences).
Never commit them.

## Going to production (INDO)

This lab calls EZVIZ with the AppSecret from the app — fine for testing, not for
release. In INDO the AppKey/AppSecret live in the Laravel API, which keeps the token,
maps cameras to projects (obyektlar) and gives the app short-lived stream URLs and
a PTZ endpoint, authorised per user via `ProjectPolicy`.
