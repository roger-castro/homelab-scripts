# homelab-scripts

A collection of Bash utility scripts written for and used across the nodes of **Nora-Net**, my self-hosted home network and server environment. Scripts are organized by host.

> These scripts are written for and tested on **Ubuntu/Debian**. If you're on a different distro, use your system's appropriate package manager to install any dependencies.

---

## Structure

```
homelab-scripts/
├── minerva/
│   ├── docker-health.sh        ← Docker container health & resource reporter
│   └── mariadb-backup.sh       ← Daily MariaDB backup with automatic pruning
└── zero-dawn/
    ├── speedtest.sh             ← Network speed test with timestamped output
    └── wifiStatus.sh            ← Wireless interface status display
```

---

## Scripts

### minerva

| Script | Description |
|--------|-------------|
| `docker-health.sh` | Displays a formatted overview of all Docker containers — name, stack, status, and uptime — followed by per-container CPU, memory, and network I/O usage. Also shows host-level memory and CPU load. |
| `mariadb-backup.sh` | Dumps all MariaDB databases to a compressed `.sql.gz` file with a timestamp. Retains backups for 30 days and prunes older files automatically. Credentials are loaded from a separate environment file — see setup instructions below. |

**Dependencies:**
- `docker-health.sh` — requires Docker, run as a user with Docker access
- `mariadb-backup.sh` — requires Docker with a running MariaDB container

---

#### mariadb-backup.sh Setup

**1. Create the credentials file:**
```bash
sudo nano /etc/mariadb-backup.env
```
Add the following line:
```
DB_PASSWORD=your_password_here
```

**2. Lock it down:**
```bash
sudo chown root:root /etc/mariadb-backup.env
sudo chmod 600 /etc/mariadb-backup.env
```

**3. Make the script executable:**
```bash
sudo chmod +x /usr/local/bin/mariadb-backup.sh
```

**4. Test it manually:**
```bash
sudo /usr/local/bin/mariadb-backup.sh
```

**5. Schedule it as a daily cron job:**
```bash
sudo crontab -e
```
Add the following line to run the backup every day at 5:00am:
```
0 5 * * * /usr/local/bin/mariadb-backup.sh
```

---

### zero-dawn

| Script | Description |
|--------|-------------|
| `speedtest.sh` | Runs a speedtest via `speedtest-cli` and saves full results to `~/speedtestResults/` with a timestamp. Prints a summary of host, download, and upload speeds to the terminal. Creates the output directory automatically if it doesn't exist. |
| `wifiStatus.sh` | Auto-detects the active wireless interface and displays IPv4 address, MAC address, and connection details including SSID. |

**Dependencies (Ubuntu/Debian):**
```bash
# speedtest.sh
sudo apt install speedtest-cli

# wifiStatus.sh
sudo apt install net-tools iw
```

---

## Installation

Scripts are stored in `/usr/local/bin/` on their respective hosts for system-wide access.

```bash
# Copy script to /usr/local/bin
sudo cp script-name.sh /usr/local/bin/script-name.sh

# Make executable
sudo chmod +x /usr/local/bin/script-name.sh

# Set ownership
sudo chown your-user:your-user /usr/local/bin/script-name.sh
```

---

## About Nora-Net

These scripts are part of a broader self-hosted homelab environment. For an overview of the full stack, see the [Nora-Net repository](https://github.com/roger-castro/Nora-Net).

---

## License

MIT License — free to use, modify, and distribute.
