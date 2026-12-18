# <img width="25" height="25" alt="image" src="https://images.seeklogo.com/logo-png/50/1/fortify-logo-png_seeklogo-506898.png" /> FortifyScanCentralClientInstaller (Fortify ScanCentral Client Installer)

A Bash script that pulls **Fortify ScanCentral Client** installation files for a specified version from **OT-Latam OneDrive** using `rclone`, installs them on a Linux server following the bundled `README.txt`, 
and configures the environment (`PATH`, `SCANCENTRAL_JAVA_HOME`, a global `scancentral` command wrapper, and optionally `client.properties`).

---

## ✨ Features

- 📦 **Versioned Backup & Installation:** Stores both downloaded files and installed binaries in versioned directories (`<base_dir>/<version>`).
- 🛡️ **Safe Re-runs:** Detects if the requested version is already installed and exits cleanly without overwriting existing files.
- 🌐 **Supports Both Usage Modes:**
  - **Fortify on Demand (FoD)**
  - **Fortify On Premise (ScanCentral SAST Controller)** — includes hidden interactive configuration of `client_auth_token` in `Core/config/client.properties` with `chmod 600`.
- ☕ **Automatic Java 17+ Detection:** Resolves the real Java binary path (`readlink -f`) and automatically sets `SCANCENTRAL_JAVA_HOME` when Java 17 or newer is present.
- ⚡ **Immediate CLI Availability:** Creates both a system-wide profile script (`/etc/profile.d/...`) and an executable wrapper (`/usr/local/bin/scancentral`).
- 🐚 **Execute or Source Safely:** When sourced (`source ./fortify_scancentral_client_installer.sh`), the installation runs in a subshell so `set -e` and `exit` cannot close your terminal, then loads `PATH` and `SCANCENTRAL_JAVA_HOME` into your current shell and cleans up temporary variables.

---

## 📂 Directory Structure

```
FortifyScanCentralClientInstaller/
|   ├── .env                                         # Defines environment variables for installation paths and configuration settings
|   └── fortify_scancentral_client_installer.sh      # Main script for installing and configuring Fortify ScanCentral Client
└──────────────────────────────────────────────
```

---

## 📋 Prerequisites

- 🐧 **Linux server** with `root` or `sudo` privileges (required to write to `/opt`, `/etc/profile.d`, and `/usr/local/bin`).
- ☁️ **[`rclone`](https://rclone.org/)** installed and configured with the OneDrive remote defined in `.env` (default: `ot-latam_onedrive`).
- ☕ **Java 17 or later** available in `PATH` (required by ScanCentral Client).
  - *Note:* If Java is missing or older than 17, the script displays a warning pointing to `/opt/Scripts/JavaInstaller/17/java_17_installer.sh` and continues without setting `SCANCENTRAL_JAVA_HOME`.
- 🧰 Standard Linux tools: `bash`, `find`, `sed`, `grep`, `readlink`, `cp`, `chmod`.

---

## 📁 Expected OneDrive Directory Layout

The script downloads files from:

```text
<ONEDRIVE_REMOTE_BASE_PATH>/<VERSION>/<ONEDRIVE_SCANCENTRAL_CLIENT_FOLDER>/
```

With the default `.env` (for example, version `25.4`):

```text
ot-latam_onedrive:Back Up/Fortify/Product Versions/25.4/ScanCentral/SAST/Original Patch/Client/
```

The downloaded package must contain:
- 📄 `README.txt` *(case-insensitive)*
- ▶️ `bin/scancentral`
- 🔐 `Core/config/client.properties` *(required for Fortify On Premise)*

---

## ⚙️ Configuration (`.env`)

Create a `.env` file in the **same directory** as the script:

The values are at the discretion of each user.

```env
# Defines the variables
ONEDRIVE_REMOTE_BASE_PATH=                         # OneDrive base path where the Fortify product versions are stored (ASSUMED layout: <version>/ScanCentral Client/)
ONEDRIVE_SCANCENTRAL_CLIENT_FOLDER=                # OneDrive folder name, inside each version folder, that contains the ScanCentral Client files
SCANCENTRAL_CLIENT_BACKUP_BASE_DIR=                # Back Up base directory where ScanCentral Client installation files will be stored
SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR=          # Installation base directory where ScanCentral Client will be installed
SCANCENTRAL_CLIENT_PROFILE_FILE=                   # Profile script that adds the ScanCentral Client bin directory to the PATH
SCANCENTRAL_CLIENT_WRAPPER_FILE=                   # Wrapper that makes the 'scancentral' command available right away in the current shell (directory already in the PATH)
SCANCENTRAL_CLIENT_INSTALLATION_FILES_BASE_DIR=    # Base directory with the ScanCentral Client installation files already on the server (<base dir>/<version>), used by fortify_scancentral_client_installer.sh
```

### 🔑 Environment Variables

| Variable | Description | Default / Example |
| --- | --- | --- |
| `ONEDRIVE_REMOTE_BASE_PATH` | `rclone` remote and base OneDrive path where Fortify product versions are stored. | `ot-latam_onedrive:Back Up/Fortify/Product Versions` |
| `ONEDRIVE_SCANCENTRAL_CLIENT_FOLDER` | Subfolder inside each `<version>` directory containing the ScanCentral Client files. | `ScanCentral/SAST/Original Patch/Client` |
| `SCANCENTRAL_CLIENT_BACKUP_BASE_DIR` | Local base directory where files pulled from OneDrive are stored (`<dir>/<version>`). | `/home/Fortify_ScanCentral_Client` |
| `SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR` | Target base directory for installation (`<dir>/<version>`). **⚠️ Must not contain spaces.** | `/opt/Fortify_ScanCentral_Client/25.2` |
| `SCANCENTRAL_CLIENT_PROFILE_FILE` | System-wide profile script created to export `PATH` and `SCANCENTRAL_JAVA_HOME` for all users. | `/etc/profile.d/fortify_scancentral_client.sh` |
| `SCANCENTRAL_CLIENT_WRAPPER_FILE` | Wrapper script placed in an existing `PATH` directory so `scancentral` works immediately. | `/usr/local/bin/scancentral` |
| `SCANCENTRAL_CLIENT_INSTALLATION_FILES_BASE_DIR` | Local installation files base directory (`<dir>/<version>`), kept in `.env` for local-installer compatibility *(not used directly in the OneDrive pull flow)*. | `/home/Fortify_ScanCentral_Client` |

---

## 🛠️ Usage

First, make the script executable:

```bash
chmod +x fortify_scancentral_client_installer.sh
```

### ▶️ Option 1: Execute the Script (Recommended)

```bash
sudo ./fortify_scancentral_client_installer.sh
```

`scancentral` will be available right away via the wrapper at `$SCANCENTRAL_CLIENT_WRAPPER_FILE` (`/usr/local/bin/scancentral`).

### 🔄 Option 2: Source the Script

```bash
source ./fortify_scancentral_client_installer.sh
```

*(Run from a root shell when writing to `/opt`, `/etc/profile.d`, and `/usr/local/bin`.)*  
Sourcing runs the installation inside a subshell and automatically loads `$SCANCENTRAL_CLIENT_PROFILE_FILE` (`PATH` and `SCANCENTRAL_JAVA_HOME`) into your current shell.

---

## 💬 Interactive Prompts

When running the script, you will be asked for:

1. 🏷️ **ScanCentral Client Version** — e.g., `23.2`, `24.2`, `24.4`, `25.2`, `25.4`, `26.2`, `26.4`.
2. 🧭 **Usage Mode:**
   - `1` — **Fortify on Demand** *(skips `client.properties` token setup)*
   - `2` — **Fortify On Premise (ScanCentral SAST Controller)**
3. 🔐 **`client_auth_token`** *(On Premise only, hidden input)* — must match the token configured in the Controller's `config.properties`. Press **Enter** to skip and configure it later.

---

## 🔄 What the Script Does

1. ⚙️ **Loads `.env`** from the directory where the script resides.
2. ✔️ **Validates inputs & paths** (non-empty version, valid usage choice `1` or `2`, and no spaces in the installation directory).
3. 🔍 **Checks existing installations** and exits cleanly (`0`) if `<SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR>/<version>` already contains files.
4. 📂 **Creates directories** for the backup and installation paths.
5. ⬇️ **Pulls files from OneDrive** using `rclone copy ... -P` and lists all downloaded files.
6. 📖 **Reads `README.txt`** and locates `bin/scancentral`.
7. ☕ **Detects Java 17+** to set `SCANCENTRAL_JAVA_HOME`.
8. 📋 **Installs ScanCentral Client** into `<SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR>/<version>` and runs `chmod +x` on `bin/*`.
9. 🌍 **Configures environment:**
   - Writes `$SCANCENTRAL_CLIENT_PROFILE_FILE` (`PATH` and `SCANCENTRAL_JAVA_HOME`).
   - Writes `$SCANCENTRAL_CLIENT_WRAPPER_FILE` (`chmod 755`) and clears the shell command hash (`hash -r`).
10. 🔐 **Sets `client_auth_token`** *(Fortify On Premise only)* in `Core/config/client.properties` and locks permissions to `600`.
11. ✅ **Verifies installation** by executing `scancentral -h`.

---

## ✅ Post-Installation Verification

Confirm that `scancentral` is accessible and responding:

```bash
which scancentral
scancentral -h
```

If you chose **Fortify On Premise** and left `client_auth_token` empty during installation, configure it before running scans against the Controller:

```bash
vi /opt/Fortify_ScanCentral_Client/<version>/Core/config/client.properties
chmod 600 /opt/Fortify_ScanCentral_Client/<version>/Core/config/client.properties
```

---

## 🔧 Troubleshooting

- ❌ **`Error: The installation path '...' contains spaces`**  
  ScanCentral Client does not support spaces in its installation path. Update `SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR` in `.env` to a path without spaces.
- ⚠️ **`Warning: Java was not found` / `version '< 17'`**  
  Install Java 17+ (e.g., `/opt/Scripts/JavaInstaller/17/java_17_installer.sh`), ensure `java` is in `PATH`, and re-run the script (or update `SCANCENTRAL_JAVA_HOME` in `$SCANCENTRAL_CLIENT_PROFILE_FILE` and `$SCANCENTRAL_CLIENT_WRAPPER_FILE`).
- ☁️ **`rclone` fails to download files**  
  Check your configured remotes (`rclone listremotes`) and verify the version exists under `<ONEDRIVE_REMOTE_BASE_PATH>/<version>/<ONEDRIVE_SCANCENTRAL_CLIENT_FOLDER>/`.
- 🔁 **Need to reinstall an existing version**  
  The script skips installation if `<SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR>/<version>` is non-empty. Remove or move that directory first if you want a clean reinstall.
- 🔒 **Permission denied on `/opt`, `/etc/profile.d`, or `/usr/local/bin`**  
  Run the script with `sudo` or as `root`.

---

## 🧾 License

This project is part of the **💻 FortifyScripts Utilities** suite.
Use according to your organization’s internal deployment and licensing guidelines.
