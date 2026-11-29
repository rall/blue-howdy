# Blue-Howdy

Bluefin and Bazzite images with **Howdy face authentication** pre-installed.

This is an alternative to installing Howdy via `rpm-ostree` yourself. These images include Howdy from the [starfish/howdy-beta](https://copr.fedorainfracloud.org/coprs/starfish/howdy-beta/) COPR, which provides Fedora 45 support.

---

## Available Images

Images are based on Bluefin and Bazzite variants (Fedora 45 / `stable` only):

- `bluefin-howdy`, `bluefin-dx-howdy`, `bluefin-nvidia-open-howdy`, `bluefin-dx-nvidia-open-howdy`
- `bazzite-howdy`, `bazzite-dx-howdy`, `bazzite-dx-nvidia-howdy`, `bazzite-dx-nvidia-gnome-howdy`

---

## Disk Images

Pre-built qcow2 images are available for direct download:

**https://images.rosybone.farm**

For example:
- `https://images.rosybone.farm/bluefin-howdy/stable/qcow2/`

Images are rebuilt automatically on every container image update.

Anaconda ISO builds are paused (an upstream bootc-image-builder bug with Fedora 45
derivatives). To install fresh, use the stock Bluefin or Bazzite ISO and then follow
the Quick Start below to `bootc switch` to a howdy image.

---

## Quick Start

1. Switch to the image:

```bash
sudo bootc switch ghcr.io/rall/bluefin-dx-nvidia-open-howdy:stable
```

2. Reboot.

3. Switch again with signature enforcement. The image ships a policy that
   trusts this repo's `cosign.pub`, so from here on every update is verified:

```bash
sudo bootc switch --enforce-container-sigpolicy ghcr.io/rall/bluefin-dx-nvidia-open-howdy:stable
```

4. Enable Howdy authentication:

```bash
ujust howdy-enable
```

5. Pick the right camera:

```bash
ujust howdy-camera-picker
```

6. Add your face:

```bash
sudo howdy add
```

7. Test with `sudo -k whoami` — Howdy should authenticate via face recognition.

---

## Commands

### Enable/Disable Howdy

```bash
ujust howdy-enable   # Enable Howdy (sudo/polkit + GDM unlock)
ujust howdy-disable  # Disable Howdy
ujust howdy-status   # Show current status
```

Howdy is used for sudo, polkit and unlocking the GDM lock screen (including after suspend). The first login after boot always asks for your password, so GNOME Keyring unlocks from it.

### Camera Configuration

```bash
ujust howdy-camera-picker
```

Interactively tests each `/dev/video*` device with `howdy test` and lets you pick the right IR camera.

### IR Emitter

Many IR cameras need their emitter explicitly enabled via a UVC control command. The camera picker (`ujust howdy-camera-picker`) detects this automatically — if frames are too dark, it offers to run [linux-enable-ir-emitter](https://github.com/EmixamPP/linux-enable-ir-emitter) to find the correct UVC control, then enables a systemd service to persist it across reboots and suspend/resume.

To manage the IR emitter service manually: `sudo systemctl enable|disable|status linux-enable-ir-emitter.service`.

---

## How It Works

`howdy-pam enable` configures Howdy in two places; `password-auth` itself is never patched:

- **sudo/polkit** (`system-auth`): face authentication via Howdy
- **GDM lock screen** (`/etc/pam.d/gdm-password-auth-substack`, an override of the vendor file in `/usr/lib/pam.d`): a session gate (`/usr/libexec/howdy-session-gate`) lets Howdy run only if you already have a logged-in session — i.e. when unlocking, including after suspend/resume. Password still works as a fallback.
- **GDM boot login**: no session exists yet, so the gate skips Howdy and you type your password — GNOME Keyring unlocks from it.

A systemd path unit (`howdy-pam.path`) watches for authselect changes and re-applies the Howdy PAM line automatically, so configuration persists across `authselect select` operations. Works correctly on immutable Fedora variants (Silverblue, Kinoite, etc.).

---

## Building Locally

```bash
podman build \
  --build-arg BASE_IMAGE=ghcr.io/ublue-os/bluefin-dx-nvidia-open:stable \
  -t blue-howdy:stable .

sudo bootc switch localhost/blue-howdy:stable
```

---

## Troubleshooting

**Howdy not working for sudo**: Run `ujust howdy-enable` to enable authentication.

**Wrong camera selected**: Run `ujust howdy-camera-picker` to select the correct IR camera.

**Upgraded from an older image**: Run `ujust howdy-enable` to clean up stale PAM entries from previous versions (manual PAM editing, howdy-authselect, suspend hooks).

**All frames too dark / IR emitter not working**: Re-run `ujust howdy-camera-picker` — it will detect the dark frames and offer to configure the IR emitter automatically.

**IR emitter stops working after sleep**: Ensure the systemd service is enabled: `sudo systemctl enable --now linux-enable-ir-emitter.service`. It automatically re-runs after every suspend/resume cycle.
