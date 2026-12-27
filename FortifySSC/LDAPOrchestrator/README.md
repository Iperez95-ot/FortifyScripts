# <img width="25" height="25" alt="image" src="https://yt3.googleusercontent.com/ytc/AIdro_nXujKqUIcKJQKDqYDtXTrxZScdk8WajwZk1aMNtkxPcAg=s160-c-k-c0x00ffffff-no-rj" /> LDAP Services Orchestrators for OpenText Application Security (Fortify SSC) (LDAPOrchestrator)

A pair of interactive Bash orchestrator scripts that automate the full **deployment**, **Fortify SSC integration**, and **reverse-order destruction** 
of containerized LDAP services (**eDirectory Application**, **IdentityConsole**, and **eDirectory API**) 
for **OpenText Application Security (Fortify Software Security Center)** versions `25.2`, `25.4`, `26.1`, and beyond.

---

## 📦 Scripts Included

| Script | Role | Description |
| --- | --- | --- |
| 🚀 **Deployment Orchestrator** | Builder | Pulls installation files from OneDrive, deploys eDirectory, IdentityConsole, and eDirectory API Docker containers, configures LDAP in Fortify SSC, creates LDAP users/groups, and adds LDAP entities in Fortify SSC. |
| 💥 **Destruction Orchestrator** | Destroyer | Tears down eDirectory API, IdentityConsole Application, and eDirectory Application containers in reverse order, removing certificates, static IP routes, and the eDirectory Docker volume (after explicit confirmation). |

---

## ✨ Features

- 🔒 **Root Privilege Enforcement:** Verifies `EUID == 0` (`root` or `sudo`) before making any system changes.
- 🛑 **Fail-Fast Execution:** Runs with `set -e` and `set -o pipefail` so any failed sub-script immediately halts the orchestration with its exit code.
- 🏷️ **Version-Driven Execution:** Prompts interactively for both the **eDirectory** version (e.g., `9.3.1`, `9.3.3`) and the **IdentityConsole / eDirectory API** version (e.g., `25.2`, `25.4`, `26.1`).
- 🔌 **Unified `.sh` & `.py` Runner:** Executes Bash (`.sh`) and Python 3 (`.py`) sub-scripts inside isolated subshells from each step's target directory.
- 📝 **Dual Terminal & File Logging:** Captures both `stdout` and `stderr` with timestamps to timestamped log files under `/var/log/` using `tee`.
- ⚠️ **Destruction Safety Guard:** Displays a prominent warning and requires typing exact `yes` before deleting containers, certificates, static routes, or LDAP data volumes.

---

## 📋 Prerequisites

- 🐧 **Linux server** with `root` or `sudo` privileges.
- 🐳 **Docker** installed and running.
- 🐚 **Bash** and **Python 3** (`python3`) with all Python dependencies required by the Fortify SSC and eDirectory API scripts.
- ☁️ **`rclone`** installed and configured for OneDrive (required for Step 1 of the Deployment Orchestrator).
- 🛡️ **Fortify SSC** running and accessible (required for Steps 5 and 7 of the LDAP Deployment Orchestrator).
- 📁 All child builder, destroyer, and API scripts present under a `BASE_DIR`.

---

## 📂 Directory Structure

```
LDAPOrchestrator/                                    
├── builder/                                         # Deployment orchestrator folder.
│   ├── .env                                         # LDAP Builder Orchestrator script environment variables (BASE_DIR, LOG_FILE).
│   └── ldap_containers_builder_orchestrator.sh      # Script that deploys the LDAP services & integrates with Fortify SSC.
├── destroyer/                                       # Destruction orchestrator folder.
│   ├── .env                                         # LDAP Destroyer Orchestrator script environment variables (BASE_DIR, LOG_FILE).
│   └── ldap_containers_destroyer_orchestrator.sh    # Script that destroys the LDAP services in reverse order.
└────────────────────────────────────────────────
```

---

## ⚙️ Configuration (`.env`)

Each orchestrator loads a `.env` file from the **current working directory** (`if [ -f .env ]`). Always run each script from the directory containing its corresponding `.env` file.

### 🚀 Deployment Orchestrator `.env`

The values are at the discretion of each user.

```makefile
BASE_DIR=""    # Base directory containing the LDAPDockerContainer and FortifySSCAPIScripts folders.
LOG_FILE=""    # Path to the log file where the orchestrator execution output will be saved.
```

### 💥 Destruction Orchestrator `.env`

The values are at the discretion of each user.

```makefile
# Defines the local variables used in the script
BASE_DIR=""    # Base directory containing the LDAPDockerContainer and FortifySSCAPIScripts folders.
LOG_FILE=""    # Path to the log file where the orchestrator execution output will be saved.
```

### 🔑 Variable Reference

| Variable | Description | Default |
| --- | --- | --- |
| `BASE_DIR` | Root directory containing `LDAPDockerContainer/` folder and `FortifySSCAPIScripts/` folder. | e.g.:` /opt` |
| `LOG_FILE` | Output path for the timestamped execution log file (parent directory is created automatically). | e.g.: `/var/log/ldap_orchestrator_<timestamp>.log` / e.g.: `/var/log/ldap_destroyer_orchestrator_<timestamp>.log` |

---

## 🔄 Orchestration Workflows

### 🚀 1. Deployment Workflow (7 Steps)

| Step | Stage | Script Executed |
| :---: | --- | --- |
| **1** | ☁️ **OneDrive Files Pull** | `LDAPDockerContainer/DockerInstallationFilesPull/edirectory_identityconsole_one_drive_installation_files_pull.sh` |
| **2** | 🏗️ **eDirectory Application Deployment** | `LDAPDockerContainer/EDirectory/<EDIRECTORY_VERSION>/docker_management_scripts/builder/edirectory_docker_container_builder.sh` |
| **3** | 🖥️ **IdentityConsole Application Deployment** | `LDAPDockerContainer/IdentityConsole/<IDENTITYCONSOLE_VERSION>/docker_management_scripts/builder/identityconsole_docker_container_builder.sh` |
| **4** | 🔌 **eDirectory API Deployment** | `LDAPDockerContainer/EDirectoryAPI/<IDENTITYCONSOLE_VERSION>/docker_management_scripts/builder/edirectory_api_docker_container_builder.sh` |
| **5** | ⚙️ **Configure LDAP Server on Fortify SSC** | `FortifySSCAPIScripts/CreateLDAPServerConfig/CreateLDAPServerConfig.py` |
| **6** | 👥 **LDAP Users & Groups Creation** | `LDAPDockerContainer/EDirectoryAPI/edir_api_scripts/eDirectoryUsersGroupsCreation/eDirectoryUsersGroupsCreation.py` |
| **7** | 🔗 **Add LDAP Entities on Fortify SSC** | `FortifySSCAPIScripts/AddLDAPEntities/AddLDAPEntities.py` |

---

### 💥 2. Destruction Workflow (3 Steps — Reverse Order)

| Step | Stage | Script Executed |
| :---: | --- | --- |
| **1** | 🗑️ **eDirectory API Destruction** *(API & Swagger containers)* | `LDAPDockerContainer/EDirectoryAPI/<IDENTITYCONSOLE_VERSION>/docker_management_scripts/destroyer/edirectory_api_docker_container_destroyer.sh` |
| **2** | 🗑️ **IdentityConsole Destruction** | `LDAPDockerContainer/IdentityConsole/<IDENTITYCONSOLE_VERSION>/docker_management_scripts/destroyer/identityconsole_docker_container_destroyer.sh` |
| **3** | 🗑️ **eDirectory Destruction** *(container, certs, static routes & Docker volume)* | `LDAPDockerContainer/EDirectory/<EDIRECTORY_VERSION>/docker_management_scripts/destroyer/edirectory_docker_container_destroyer.sh` |

> ⚠️ **Permanent Data Loss Warning:** The Destruction Orchestrator permanently removes the **eDirectory Docker volume** (all LDAP users, groups, and directory data), certificates, and static IP routes.  
> ℹ️ **Note:** It only removes the Docker LDAP infrastructure—it does **not** remove existing LDAP server configurations or entities inside Fortify SSC.

---

## 🛠️ Usage

Make the scripts executable:

```bash
chmod +x ldap_containers_builder_orchestrator.sh ldap_containers_destroyer_orchestrator.sh
```

### ▶️ Deploy LDAP Services & Integrate with Fortify SSC

Navigate to the folder containing the Deployment Orchestrator and its `.env`, then run as `root` (or with `sudo`):

```bash
cd /path/to/deployment-orchestrator
sudo ./ldap_containers_builder_orchestrator.sh
```

**Interactive prompts:**
1. 🏷️ **eDirectory version** — e.g.,`9.3.1`, `9.3.2`, `9.3.3`
2. 🏷️ **IdentityConsole version** — e.g., `25.2`, `25.4`, `26.1` *(also used for eDirectory API)*

---

### 💣 Destroy LDAP Services

Navigate to the folder containing the Destruction Orchestrator and its `.env`, then run as `root` (or with `sudo`):

```bash
cd /path/to/destruction-orchestrator
sudo ./ldap_containers_destroyer_orchestrator.sh
```

**Interactive prompts:**
1. 🏷️ **eDirectory version** — e.g., `9.3.1`, `9.3.2`, `9.3.3`
2. 🏷️ **IdentityConsole version** — e.g., `25.2`, `25.4`, `26.1` *(also used for eDirectory API)*
3. ✅ **Confirmation** — type `yes` to proceed *(any other input safely cancels the operation with exit code `0`)*.

---

## 📜 Logging

Every execution creates a timestamped log file capturing the full output of all steps:

- 🚀 **Deployment logs:** `/var/log/ldap_orchestrator_YYYYMMDD_HHMMSS.log`
- 💥 **Destruction logs:** `/var/log/ldap_destroyer_orchestrator_YYYYMMDD_HHMMSS.log`

---

## 🔧 Troubleshooting

- 🔒 **`[ERROR] This script needs root privileges`**  
  Run the script with `sudo` or as the `root` user.
- 📂 **`[ERROR] The directory '/opt/Scripts/...' does not exist`**  
  Verify that:
  1. You ran the script from the directory containing its `.env` file (so `BASE_DIR` is loaded).
  2. The versions you entered (`EDIRECTORY_VERSION` and `IDENTITYCONSOLE_VERSION`) match existing folders under `BASE_DIR`.
- 📄 **`Couldn't find any .sh or .py script in '...'`**  
  Confirm that the expected builder, destroyer, or Python API script exists inside the target step folder.
- ❌ **`[FAILED] The step X (...) failed with error code: N`**  
  Inspect the corresponding timestamped log file in `/var/log/` to view the exact error returned by that step's sub-script.

---

## 🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. 
Use according to your organization’s internal deployment and licensing guidelines.
