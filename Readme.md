# LTspice Headless Installer (Wine + Xvfb)

Run LTspice headlessly on a Linux server using Wine and Xvfb.

## Designed for

- Headless VPS servers
- SSH-only machines
- CI/CD pipelines
- Batch simulation environments
- No desktop environment required

## Features

- Fully automated installation
- System-wide `ltspice` command
- Clean headless execution using `xvfb-run`

## Requirements

- Debian / Ubuntu-based system
- Root access (sudo)

## Installation

### 1. Clone repo

Run the following commands:

- `git clone https://github.com/AdhamMagdyA/ltspice-server.git`
- `cd ltspice-server`

### 1. Run installer

```bash
sudo bash install.sh
```

The installer will:

- Enable i386 architecture 
- Install required packages:
  - `wine64`
  - `wine32`
  - `winbind`
  - `cabextract`
  - `xvfb`
- Create `/opt/ltspice`
- Initialize a dedicated Wine prefix
- Install LTspice silently
- Create system-wide launcher at:
  - `/usr/local/bin/ltspice`

## Usage

Run simulations in batch mode:

```bash
ltspice your_file.asc
```

Output files will appear in the same directory:

- `your_file.raw`
- `your_file.log`

No GUI required.

## How It Works

The launcher wraps LTspice with:

```bash
xvfb-run -a wine ...
```

This:

- Starts a temporary virtual X server
- Runs LTspice in batch mode
- Automatically cleans up after completion
- Works over SSH
- Requires no persistent X session


## Installation Location

- **Wine prefix:** `/opt/ltspice/prefix`
- **LTspice executable inside prefix:** `drive_c/Program Files/ADI/LTspice/LTspice.exe`
- **System launcher:** `/usr/local/bin/ltspice`

## Uninstall

To remove everything:

```bash
sudo rm -rf /opt/ltspice
sudo rm -f /usr/local/bin/ltspice
```

**Optional** (remove Wine system-wide):

```bash
sudo apt remove --purge wine64 wine32 winbind cabextract xvfb
```

## Designed For

- Simulation servers
- CI runners
- Automated regression testing
- Parallel simulation nodes
- Cloud compute instances

## Notes

- No graphical desktop environment is required.
- No DISPLAY variable configuration is needed.
- No systemd service is created.
- No persistent X server runs in the background.
- Everything is launched only when `ltspice` is executed.

## License

This repository provides an installer wrapper.
LTspice itself is provided by Analog Devices and is subject to its own license.
