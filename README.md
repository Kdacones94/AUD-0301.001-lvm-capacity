category: Storage & Filesystems
script number: AUD-0301.001

# AUD-0301.001: lvm-capacity

## Project Summary
Audits LVM volume group free-space thresholds and logical volume active states. Distributed as a named Git submodule (`submodules/AUD-0301.001-lvm-capacity`) within [`Kdacones94/Debian-Systemd-Example-Services`](https://github.com/Kdacones94/Debian-Systemd-Example-Services.git) for Debian 13 (Trixie).

## Package Dependencies
Required Debian packages for this submodule and runtime service:

| Package | Role & Purpose |
| :--- | :--- |
| `lvm2` | Required runtime/tooling package for `AUD-0301.001` |
| `gawk` | Required runtime/tooling package for `AUD-0301.001` |
| `coreutils` | Required runtime/tooling package for `AUD-0301.001` |
| `systemd` | Required runtime/tooling package for `AUD-0301.001` |

## Directory Structure
```text
submodules/AUD-0301.001-lvm-capacity/
├── bin/
│   └── AUD-0301.001-lvm-capacity.sh          # Main idempotent administration script
├── systemd/
│   ├── AUD-0301.001-lvm-capacity.service     # Hardened oneshot systemd service unit
│   └── AUD-0301.001-lvm-capacity.timer       # Recurring systemd timer unit
├── metadata/
│   ├── manifest.json             # Submodule metadata and dependencies
│   └── MANIFEST.sha256           # SHA-256 checksums of repository files
├── .env.example                  # Default environment variable template
├── .gitignore                    # Git ignore patterns
├── CHANGELOG.md                  # Release changelog
├── LICENSE                       # MIT License
└── README.md                     # Submodule documentation
```

## File Descriptions & Target Locations
| Repository File | Installed Path on Debian | Purpose |
| :--- | :--- | :--- |
| `bin/AUD-0301.001-lvm-capacity.sh` | `/usr/local/sbin/AUD-0301.001-lvm-capacity.sh` | Idempotent Bash script (`0750`). |
| `systemd/AUD-0301.001-lvm-capacity.service` | `/etc/systemd/system/AUD-0301.001-lvm-capacity.service` | Hardened `oneshot` service (`0644`). |
| `systemd/AUD-0301.001-lvm-capacity.timer` | `/etc/systemd/system/AUD-0301.001-lvm-capacity.timer` | Recurring `systemd` timer (`*-*-* 00/6:00:00`, `0644`). |
| `.env.example` | `/etc/default/AUD-0301.001-lvm-capacity` | Configuration overrides (`0640`). |

## Setup Instructions
```bash
git submodule add https://github.com/Kdacones94/AUD-0301.001-lvm-capacity.git submodules/AUD-0301.001-lvm-capacity
sudo install -m 0750 bin/AUD-0301.001-lvm-capacity.sh /usr/local/sbin/
sudo install -m 0640 .env.example /etc/default/AUD-0301.001-lvm-capacity
sudo install -m 0644 systemd/AUD-0301.001-lvm-capacity.* /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable --now AUD-0301.001-lvm-capacity.timer
```
