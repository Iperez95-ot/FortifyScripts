# <img width="25" height="25" alt="image" src="https://miro.medium.com/v2/resize:fit:560/format:webp/1*NRgojJ9tSeFuPPTkEWRDPA.png" /> Fortify SSC Deployment Orchestrator (FortifySSCInstallationOrchestrator)

An interactive Bash orchestrator script that automates the end-to-end deployment and configuration of **OpenText Application Security (Fortify Software Security Center / SSC)** 
versions `23.2`, `24.2`, `24.4`, `25.2`, `25.4`, `26.2`, `26.4`, and beyond on a Linux server.

---

## ✨ Features

- 🔒 **Root Privilege Check:** Ensures the script is executed with `root` or `sudo` privileges (`EUID == 0`).
- 🛑 **Fail-Fast Execution:** Uses `set -e` and `set -o pipefail` so any failed step immediately halts the deployment and reports its exit code.
- 🧠 **Version-Aware Stack Selection:** Automatically chooses the right **Java JDK**, **Apache Tomcat** version, **SSL config**, and **systemd service name** based on the requested Fortify SSC version.
- 🔌 **Unified `.sh` & `.py` Runner:** Executes both Bash (`.sh`) and Python 3 (`.py`) sub-scripts inside isolated subshells from each step's directory.
- ⏸️ **Guided Initial Setup Pause:** Pauses after deploying SSC and its MySQL database so you can complete the browser-based **Fortify SSC Initial Setup**, then restarts Tomcat automatically before applying SSL, updating the admin password, and uploading Rulepacks.
- 📜 **Dual Terminal & File Logging:** Streams colorized output with timestamps to both the console and a timestamped log file under `/var/log/` via `tee`.

---

## 📋 Prerequisites

- 🐧 **Linux server** with `root` or `sudo` privileges and `systemd`.
- 🐳 **Docker** installed and running (required for Step 6 — MySQL 8 Fortify SSC database container).
- 🐚 **Bash** and **Python 3** (`python3`) with required dependencies (e.g., `requests`, `python-dotenv`, `termcolor`, `urllib3`) for Step 9.
- ☁️ **`rclone`** installed and configured for OneDrive (required for Step 3).
- 📁 All child installer, configuration, and API scripts present under `BASE_DIR` (default: `/opt/Scripts`).

---

## 🔀 Version Compatibility Matrix

The orchestrator automatically maps your chosen `FORTIFY_SSC_VERSION` to the corresponding stack:

| Fortify SSC Version | ☕ Java JDK | 🐱 Apache Tomcat | 🔧 Systemd Service | 🌍 Exported Variable |
| --- | :---: | :---: | --- | --- |
| **`26.4`** | Java **25** | Tomcat **11** | `ot_application_security_tomcat` | `OT_APPLICATION_SECURITY_VERSION` |
| **`26.2`** | Java **21** | Tomcat **10** | `ot_application_security_tomcat` | `OT_APPLICATION_SECURITY_VERSION` |
| **`25.2` / `25.4`** | Java **17** | Tomcat **10** | `ot_application_security_tomcat` | `OT_APPLICATION_SECURITY_VERSION` |
| **`23.2` / `24.2` / `24.4`** *(other)* | Java **17** | Tomcat **9** | `fortify_ssc_tomcat` | `FORTIFY_SSC_VERSION` |

---

## 📂 Directory Structure

```
FortifySSCInstallationOrchestrator/             
├── .env                                        # Environment variables file (BASE_DIR, LOG_FILE).
└── fortify_ssc_installation_orchestrator.sh    # Main script that orchestrates the Fortify SSC deployment.
└───────────────────────────────────────────
```

---

## ⚙️ Configuration (`.env`)

Place a `.env` file in the **same directory** where you run the orchestrator (`if [ -f .env ]`):

The values are at the discretion of each user.

```env
# Defines the local variables used in the script
BASE_DIR="/opt/Scripts"
LOG_FILE="/var/log/fortify_ssc_$(date +'%Y%m%d_%H%M%S').log"
```

### 🔑 Variable Reference

| Variable | Description | Default |
| --- | --- | --- |
| `BASE_DIR` | Root directory containing all installer, config, Docker, and API script folders. | e.g.: `/opt` |
| `LOG_FILE` | Output path for the timestamped deployment log file (parent directory is created automatically). | e.g.: `/var/log/fortify_ssc_<YYYYMMDD_HHMMSS>.log` |

---

## 👣 Deployment Steps

| Step | Stage | Script Executed |
| :---: | --- | --- |
| **1** | ☕ **Java JDK Installation** | `JavaInstaller/{17,21,25}/java_{17,21,25}_installer.sh` |
| **2** | 🐱 **Apache Tomcat Installation** | `Tomcat{9,10,11}Installer/tomcat{9,10,11}_installer.sh` |
| **3** | ☁️ **OneDrive Files Pull** *(via `rclone`)* | `FortifySSCInstallationFilesPull/fortify_ssc_one_drive_installation_files_pull.sh` |
| **4** | ⚙️ **Tomcat Configuration & `ssc.war` Deploy** | `Tomcat{9,10,11}Config/tomcat{9,10,11}_config.sh` |
| **5** | 🐬 **MySQL 8 Installation** | `MySQL8Installer/mysql8_installer.sh` |
| **6** | 🐳 **MySQL 8 Fortify SSC DB Container Deploy** | `FortifySSCMySQLDBDockerContainer/HostlessDockerContainer/docker_management_scripts/builder/fortifyssc_db_builder.sh` |
| **6.5** | ⏸️ **Manual Pause — Fortify SSC Initial Setup** | Waits for you to finish the SSC Initial Setup wizard in the browser, then restarts `ot_application_security_tomcat` (25.2+) or `fortify_ssc_tomcat` and waits for confirmation. |
| **7** | 🔐 **Apply SSL / HTTPS to Fortify SSC** | `Tomcat{9,10,11}SSLConfig/tomcat{9,10,11}_ssl_config.sh` |
| **8** | 🔑 **Update Default Admin Password** | `FortifySSCMySQLDBDockerContainer/UpdateFortifyDefaultAdminPassword/update_fortify_default_admin_user_password.sh` |
| **9** | 📦 **Upload Fortify Rulepacks to SSC** | `FortifySSCAPIScripts/UploadFortifyRulepacksToFortifySSC/UploadFortifyRulepacksToFortifySSC.py` |

---

## 🛠️ Usage

1. Navigate to the directory containing the orchestrator script and its `.env` file:
   ```bash
   cd /path/to/fortify-ssc-orchestrator
   ```
2. Make the script executable:
   ```bash
   chmod +x fortify_ssc_orchestrator.sh
   ```
3. Run the orchestrator as `root` (or with `sudo`):
   ```bash
   sudo ./fortify_ssc_orchestrator.sh
   ```
4. Enter the target **Fortify SSC version** when prompted (e.g., `23.2`, `24.2`, `24.4`, `25.2`, `25.4`, `26.2`, `26.4`).
5. When paused at **Step 6.5**, complete the **Fortify SSC Initial Setup** in your browser, then press any key in the terminal to restart Tomcat and continue through Steps 7–9.

---

## 📜 Logging

Every run writes timestamped `stdout` and `stderr` output to:

```text
/var/log/fortify_ssc_YYYYMMDD_HHMMSS.log
```

---

## 🔧 Troubleshooting

- 🔒 **`[ERROR] This script needs root privileges`**  
  Execute the script with `sudo` or from a `root` shell.
- 📂 **`[ERROR] The directory '/opt/Scripts/...' does not exist`**  
  Make sure you run the script from the folder containing `.env` (so `BASE_DIR` is loaded) and verify that the expected installer/config folder exists under `BASE_DIR`.
- ❌ **`[FAILED] The step X (...) failed with error code: N`**  
  Check the timestamped log file in `/var/log/` to see the exact error thrown by that step's sub-script.
- ⏸️ **Step 7–9 fails right after Step 6.5**  
  After Tomcat restarts in Step 6.5, wait until Fortify SSC finishes initializing before pressing a key to continue so SSL, password update, and Rulepack API calls succeed.

---

## 🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. 
Use according to your organization’s internal deployment and licensing guidelines.
