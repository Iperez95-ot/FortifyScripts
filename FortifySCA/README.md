# <img width="25" height="25" alt="image" src="https://cdn-1.webcatalog.io/catalog/opentext/opentext-icon-filled-256.png?v=1714775350456" /> FortifySCA Automation Scripts

A collection of Linux automation scripts for installing, configuring, and managing **Fortify Static Code Analyzer (SCA)**/**OpenText Application Security Testing (SAST)**, 
and all required DevSecOps dependencies and runtimes on a server.

---

## 📂 Directory Contents

| Folder | Description |
| :--- | :--- |
| <img width="25" height="25" alt="image" src="https://github.com/debricked/cli/blob/main/assets/CLI_logo_1024.png" /> [**DebrickedCLIInstaller**](./DebrickedCLIInstaller) | Installs or updates **Debricked Command Line Interface (DCLI)** to the latest version and configures `PATH`. |
| <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/295412/development-web-development.svg" /> [**DevToolsInstaller**](./DevToolsInstaller) | Installs compilers (`gcc`/`g++`), programming languages, databases (PostgreSQL, MySQL, MongoDB, SQLite), Android SDK/CLI, Terraform, Docker, and build tools/frameworks. |
| <img width="25" height="25" alt="image" src="https://upload.wikimedia.org/wikipedia/commons/7/7d/Microsoft_.NET_logo.svg?utm_source=en.wikipedia.org&utm_campaign=index&utm_content=original" /> [**DotNETInstaller**](./DotNETInstaller) | Installs **.NET 6 Runtime**, **.NET 8 SDK**, or **.NET 10 SDK** and provisions the Fortify SCA / OpenText AST backup and installation directories. |
| <img width="25" height="25" alt="image" src="https://github.com/user-attachments/assets/d10482ad-8bff-452f-a65f-9882c5bceed3" /> [**FCLIInstaller**](./FCLIInstaller) | Installs or updates **Fortify Command Line Interface (FCLI)** to the latest version on Linux. |
| <img width="25" height="25" alt="image" src="https://www.iconsdb.com/icons/preview/green/link-xxl.png" /> [**FortifySCA&ToolsConfig**](./FortifySCA%26ToolsConfig) | Configures global symbolic links in `/usr/local/bin` for **Fortify SCA/OpenText Application and OpenText Application Security Tools**. |
| <img width="45" height="25" alt="image" src="https://1000logos.net/wp-content/uploads/2023/01/OneDrive-logo.png" /> [**FortifySCA&ToolsInstallationFilesPull**](./FortifySCA%26ToolsInstallationFilesPull) | Pulls On-Premise standalone installation files for **Fortify SCA/OpenText Application Security Testing and OpenText Application Security Tools** from **OT-Latam OneDrive** using `rclone`. |
| <img width="25" height="25" alt="image" src="https://uxwing.com/wp-content/themes/uxwing/download/editing-user-action/padlock-icon.png" /> [**FortifySCASSLConfig**](./FortifySCASSLConfig) | Pulls the **Fortify SSC SSL certificate**, imports it into the Fortify SCA Application/Fortify SCA Tools Java Keystores (`cacerts`), and registers it in the system CA trust store. |
| <img width="25" height="25" alt="image" src="https://www.nicepng.com/png/full/13-131840_test-tubes-laboratory-tube-computer-icons-beaker-test.png" /> [**FortifySCASamples**](./FortifySCASamples) | Sets up the insecure sample projects workspace (`basic`, `advanced`, and 60+ GitHub vulnerable repos) for **Fortify SCA** and **Debricked** testing. |
| <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/353659/docker-icon.svg" /> [**FortifySCCDockerContainer**](./FortifySCCDockerContainer) | Docker management scripts for **Fortify SSC** container deployment and operations. |
| <img width="25" height="25" alt="image" src="https://images.seeklogo.com/logo-png/50/1/fortify-logo-png_seeklogo-506898.png" /> [**FortifyScanCentralClientInstaller**](./FortifyScanCentralClientInstaller) | Installs or updates **Fortify ScanCentral Client** to the latest version and configures `PATH`. |
| <img width="35" height="35" alt="image" src="https://miro.medium.com/v2/resize:fit:606/format:webp/1*nViWw5hFgS7l3vu1RkO3YA.png" /> [**HelmInstaller**](./HelmInstaller) | Installs or updates **Helm** (Kubernetes Package Manager) to the latest version on Linux `amd64`. |
| <img width="25" height="25" alt="image" src="https://cdn-icons-png.flaticon.com/512/226/226777.png" /> [**JavaInstaller**](./JavaInstaller) | Installs **Java OpenJDK 17** or **OpenJDK 21** on RHEL-based systems and configures `JAVA_HOME` (and `alternatives` for Java 21). |
| <img width="25" height="25" alt="image" src="https://tomcat.apache.org/res/images/tomcat.png" /> [**Tomcat11Installer**](./Tomcat11Installer) | Installs and configures **Apache Tomcat 11** for running sample insecure Java-based web applications. |
| <img width="25" height="25" alt="image" src="https://tomcat.apache.org/res/images/tomcat.png" /> [**Tomcat10Installer**](./Tomcat10Installer) | Installs and configures **Apache Tomcat 10** for running sample insecure Java-based web applications. |
| <img width="25" height="25" alt="image" src="https://tomcat.apache.org/res/images/tomcat.png" /> [**Tomcat9Installer**](./Tomcat9Installer) | Installs and configures **Apache Tomcat 9** for running sample insecure Java-based web applications. |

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
   - 🐱 `Tomcat9Installer` or `Tomcat10Installer` or `Tomcat11Installer` *(for on-prem insecure java-based web application deployments)*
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
