# <img width="25" height="25" alt="image" src="https://github.com/user-attachments/assets/d10482ad-8bff-452f-a65f-9882c5bceed3" /> FortifySSC Automation Scripts

A collection of Linux, Docker, and REST API automation scripts for provisioning, configuring, securing, and managing **Fortify Software Security Center (SSC)/OpenText Application Security** along with its supporting databases, 
application servers, LDAP directory services, and container/Kubernetes infrastructure. 

---

## 📂 Directory Contents

| Folder | Description |
| :--- | :--- |
| 📦 [**DockerRegistryContainer**](./DockerRegistryContainer) | Deploys a custom/private Docker Registry (Backend + UI) to store Fortify Lab Docker images. |
| ⌨️ [**FCLIInstaller**](./FCLIInstaller) | Installs or updates the **Fortify Command Line Interface (FCLI)** to the latest version on Linux. |
| 🐳 [**FortifyDockterImagesPull**](./FortifyDockterImagesPull) | Pulls Fortify Docker images from **Fortify Docker Hub** and pushes them into your private Docker Registry. |
| ⚙️ [**FortifySCCConfig**](./FortifySCCConfig) | Configuration scripts and automation for **Fortify SSC**. |
| 🔐 [**FortifySCCSASTCertificateConfig**](./FortifySCCSASTCertificateConfig) | Configures SAST and SSL certificates for **Fortify SSC** integration. |
| 🔌 [**FortifySSCAPIScripts**](./FortifySSCAPIScripts) | Automation scripts using the **Fortify SSC REST API** (e.g., token management, Rulepack updates). |
| ☁️ [**FortifySSCInstallationFilesPull**](./FortifySSCInstallationFilesPull) | Downloads **Fortify SSC** binary installation files from **OneDrive** using `rclone`. |
| 🛢️ [**FortifySSCMySQLDBDockerContainer**](./FortifySSCMySQLDBDockerContainer) | Creates and configures a **MySQL Server Docker Container** to host the Fortify SSC database. |
| 🎼 [**FortifySSCOrchestrator**](./FortifySSCOrchestrator) | Orchestration scripts to automate end-to-end **Fortify SSC** environment setup and workflows. |
| ☸️ [**HelmInstaller**](./HelmInstaller) | Installs or updates **Helm** (Kubernetes Package Manager) to the latest version on Linux. |
| ☕ [**JavaInstaller**](./JavaInstaller) | Installs **Java OpenJDK** versions required by your Fortify SSC release and configures `JAVA_HOME`. |
| 🗂️ [**LDAPDockerContainer**](./LDAPDockerContainer) | Deploys **OpenText eDirectory**, **eDirectory API**, and **IdentityConsole** Docker containers for Fortify SSC LDAP authentication. |
| 🐬 [**MySQL8Installer**](./MySQL8Installer) | Installs **MySQL 8.0 Client** on a Linux system. |
| 🐮 [**RancherDockerContainer**](./RancherDockerContainer) | Deploys a **Rancher** Docker container for Kubernetes and container cluster management. |
| ⚙️ [**Tomcat10Config**](./Tomcat10Config) | Configures **Apache Tomcat 10** (service and JVM memory settings) for Fortify SSC. |
| 🐱 [**Tomcat10Installer**](./Tomcat10Installer) | Installs **Apache Tomcat 10.x** on Linux for Fortify SSC deployment. |
| 🔒 [**Tomcat10SSLConfig**](./Tomcat10SSLConfig) | Configures **SSL/TLS** certificates and HTTPS connectors for **Apache Tomcat 10**. |
| ⚙️ [**Tomcat9Config**](./Tomcat9Config) | Configures **Apache Tomcat 9** (service and JVM memory settings) for Fortify SSC. |
| 🐱 [**Tomcat9Installer**](./Tomcat9Installer) | Installs **Apache Tomcat 9.x** on Linux for Fortify SSC deployment. |
| 🔒 [**Tomcat9SSLConfig**](./Tomcat9SSLConfig) | Configures **SSL/TLS** certificates and HTTPS connectors for **Apache Tomcat 9**. |

---

## 🧭 Recommended Workflow Order

Depending on whether you are deploying **On-Premise (Tomcat)** or **Containerized / Kubernetes**, follow the relevant sequence:

1. **Base Runtimes & Clients:**
   - ☕ `JavaInstaller` *(OpenJDK version matching your Fortify SSC release)*
   - 🐬 `MySQL8Installer` *(MySQL 8.0 client)*
2. **Database, LDAP & Registry Infrastructure:**
   - 🛢️ `FortifySSCMySQLDBDockerContainer` *(MySQL DB container for SSC)*
   - 🗂️ `LDAPDockerContainer` *(eDirectory + eDir API + IdentityConsole containers)*
   - 📦 `DockerRegistryContainer` & 🐳 `FortifyDockterImagesPull` *(private registry + Fortify images)*
3. **Application Server Setup (Tomcat 9 or Tomcat 10):**
   - ☁️ `FortifySSCInstallationFilesPull` *(pull SSC binaries from OneDrive)*
   - 🐱 `Tomcat9Installer` or `Tomcat10Installer`
   - ⚙️ `Tomcat9Config` or `Tomcat10Config`
   - 🔒 `Tomcat9SSLConfig` or `Tomcat10SSLConfig`
4. **Fortify SSC Configuration, Orchestration & API Automation:**
   - ⚙️ `FortifySCCConfig` & 🔐 `FortifySCCSASTCertificateConfig`
   - 🎼 `FortifySSCOrchestrator`
   - 🔌 `FortifySSCAPIScripts`
5. **Kubernetes & CLI Tools:**
   - 🐮 `RancherDockerContainer` & ☸️ `HelmInstaller`
   - ⌨️ `FCLIInstaller`

---

## 📋 General Prerequisites

- 🐧 **OS:** RHEL-based Linux distribution (`dnf`, `systemd`, `/etc/pki/ca-trust`)
- 🐳 **Container Engine:** Docker Engine (for registry, MySQL DB, LDAP, and Rancher containers)
- 🔐 **Privileges:** `root` or `sudo` access for system packages, Tomcat setup, `/etc` changes, and Docker operations
- ⚙️ **Configuration:** Most folders rely on a local `.env` file (check each folder's individual `README.md` for required variables)
- ☁️ **OneDrive Access:** `rclone` configured with access to the OneDrive remote for installation file pulls
- 🐍 **Python 3:** Required for Python-based REST API automation in `FortifySSCAPIScripts`

---

## 🚀 Quick Usage

Navigate into the desired subfolder, review its `README.md`, configure its `.env` file, and run

🔒 Security Note

🚫 Never commit .env files, passwords, private keys, or certificates (*.env, *.crt, *.key, *.pem, *.pfx, *.conf, *.log) to the repository.
🧪 Projects created by FortifySCASamples are intentionally vulnerable—use them strictly in isolated lab/testing environments.

---

🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. Use according to your organization’s internal deployment and licensing guidelines
