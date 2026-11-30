# <img width="25" height="25" alt="image" src="https://github.com/user-attachments/assets/d10482ad-8bff-452f-a65f-9882c5bceed3" /> FortifySCA Automation Scripts

A collection of Linux automation scripts for installing, configuring, and managing **Fortify Static Code Analyzer (SCA)**/**OpenText Application Security Testing (SAST)**, 
and all required DevSecOps dependencies and runtimes.

---

## 📂 Directory Contents

| Folder | Description |
| :--- | :--- |
| 💻 [**DebrickedCLIInstaller**](./DebrickedCLIInstaller) | Installs or updates **Debricked Command Line Interface (DCLI)** to the latest version and configures `PATH`. |
| 🧰 [**DevToolsInstaller**](./DevToolsInstaller) | Installs compilers (`gcc`/`g++`), programming languages, databases (PostgreSQL, MySQL, MongoDB, SQLite), Android SDK/CLI, Terraform, Docker, and build tools/frameworks. |
| 🟣 [**DotNETInstaller**](./DotNETInstaller) | Installs **.NET 6 Runtime**, **.NET 8 SDK**, or **.NET 10 SDK** and provisions the Fortify SCA / OpenText AST backup and installation directories. |
| 🖥️ [**FCLIInstaller**](./FCLIInstaller) | Installs or updates **Fortify Command Line Interface (FCLI)** to the latest version on Linux. |
| 🔗 [**FortifySCA&ToolsConfig**](./FortifySCA%26ToolsConfig) | Configures global symbolic links in `/usr/local/bin` for **Fortify SCA/OpenText Application and OpenText Application Security Tools**. |
| ☁️ [**FortifySCA&ToolsInstallationFilesPull**](./FortifySCA%26ToolsInstallationFilesPull) | Pulls On-Premise standalone installation files for **Fortify SCA/OpenText Application Security Testing and OpenText Application Security Tools** from **OT-Latam OneDrive** using `rclone`. |
| 🔐 [**FortifySCASSLConfig**](./FortifySCASSLConfig) | Pulls the **Fortify SSC SSL certificate**, imports it into the Fortify SCA Application/Fortify SCA Tools Java Keystores (`cacerts`), and registers it in the system CA trust store. |
| 🧪 [**FortifySCASamples**](./FortifySCASamples) | Sets up the insecure sample projects workspace (`basic`, `advanced`, and 60+ GitHub vulnerable repos) for **Fortify SCA** and **Debricked** testing. |
| 🐳 [**FortifySCCDockerContainer/**](./FortifySCCDockerContainer) | Docker management scripts for **Fortify SSC** container deployment and operations. |
| ☸️ [**HelmInstaller**](./HelmInstaller) | Installs or updates **Helm** (Kubernetes Package Manager) to the latest version on Linux `amd64`. |
| ☕ [**JavaInstaller**](./JavaInstaller) | Installs **Java OpenJDK 17** or **OpenJDK 21** on RHEL-based systems and configures `JAVA_HOME` (and `alternatives` for Java 21). |
| 🐱 [**Tomcat10Installer**](./Tomcat10Installer) | Installs and configures **Apache Tomcat 10** (systemd service, SSL, and memory settings) for Fortify SSC deployment. |
| 🐱 [**Tomcat9Installer**](./Tomcat9Installer) | Installs and configures **Apache Tomcat 9** (systemd service, SSL, and memory settings) for Fortify SSC deployment. |

---

## 🧭 Recommended Workflow Order

If provisioning a fresh **Fortify SCA/OpenText Application Security Testing** environment, scripts are typically used in this order:

1. **System Runtimes & Tools:**
   - ☕ `JavaInstaller` *(OpenJDK 17 or 21 depending on your Fortify release)*
   - 🟣 `DotNETInstaller` *(.NET 6, 8, or 10 + Fortify directories)*
   - 🧰 `DevToolsInstaller` *(installation of the most common compilers, build tools, languages, and databases for security scanning with Fortify)*
2. **Fortify SCA & Tools Setup:**
   - ☁️ `FortifySCA&ToolsInstallationFilesPull` *(download Fortify SCA installation files/`.run` installers from OneDrive)*
   - 🔗 `FortifySCA&ToolsConfig` *(create global `/usr/local/bin` symlinks after installation of Fortify SCA)*
   - 🔐 `FortifySCASSLConfig` *(configuration of ssl certificates into the Fortify SCA keystores to trust the Fortify SSC SSL certificate)*
3. **Application Server, Containers & Kubernetes:**
   - 🐱 `Tomcat9Installer` or `Tomcat10Installer` *(for on-prem insecure java-based web application deployments)*
   - 🐳 `FortifySCCDockerContainer/docker_management_scripts` *(for containerized Fortify ScanCentral SAST Contoller deployment)*
   - ☸️ `HelmInstaller` *(for Kubernetes deployments)*
4. **CLI & Testing:**
   - 🖥️ `FCLIInstaller` & 💻 `DebrickedCLIInstaller` *(cli based application to interact with Fortify & Debricked)*
   - 🧪 `FortifySCASamples` *(set up vulnerable sample projects for validation/testing Fortify capabilites)*

---

## 📋 General Prerequisites

- 🐧 **OS:** RHEL-based Linux distribution (`dnf`, `systemd`, `/etc/pki/ca-trust`)
- 🔐 **Privileges:** `root` or `sudo` access for system package installation, `/opt` directories, `/usr/local/bin` symlinks, and `/etc` configuration
- ⚙️ **Configuration:** Most scripts expect a `.env` file in their working directory (see each folder's individual `README.md` for required variables)
- ☁️ **OneDrive Access:** `rclone` configured with the `ot-latam_onedrive` remote for installer download scripts

---

## 🚀 Quick Usage

Navigate into the specific folder you need, review its `README.md`, configure its `.env` file, and run the script:

```bash
cd <FolderName>
chmod +x <script_name>.sh
sudo ./<script_name>.sh
```

---

## 🔒 Security Note

- 🚫 Never commit `.env` files, passwords, private keys, or certificates (`*.env`, `*.crt`, `*.key`, `*.pem`, `*.pfx`, `*.conf`, `*.log`) to the repository.
- 🧪 Projects created by `FortifySCASamples` are **intentionally vulnerable**—use them strictly in isolated lab/testing environments.

## 🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. Use according to your organization’s internal deployment and licensing guidelines
