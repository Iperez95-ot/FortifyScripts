# <img width="25" height="25" alt="image" src="https://tomcat.apache.org/res/images/tomcat.png" /> Tomcat11Installer (Apache Tomcat 11.x Installation Script)

This script automates the installation of **Apache Tomcat 11.x** on a Linux system and prepares directories for **OpenText Application Security (Fortify SSC)** 
versions **26.4** and **beyond** integration.
It handles directory creation, environment variable loading, Tomcat download, and extraction automatically.

---

## ⚙️ Features

* 📦 Installs the latest available **Tomcat 11.x** version dynamically.
* 🧩 Integrates with **Fortify Software Security Center** directory structure.
* 📁 Automatically creates installation and application directories.
* 🌱 Reads environment variables from `.env` file.
* 🧹 Clean and color-coded output for easy readability.
* ⏱️ Exits early if directories already exist.

---

## 🗂️ Directory Structure

```
Tomcat101Installer/
|   ├── .env                      # Defines environment variables for Apache Tomcat 11 installation paths and configuration settings
|   └── tomcat11_installer.sh     # Main script for downloading, installing, and configuring Apache Tomcat 10 on Linux
└────────────────────────────
```

---

## 🧾 Requirements

* 🐧 Linux-based OS (RHEL, CentOS, Ubuntu, etc.).
* 📥 `curl` and `wget` installed.
* 📦 `tar` utility available.
* 🌍 Internet access to download Apache Tomcat.
* ✅ `.env` file configured with the following variables:

The values are at the discretion of each user.

  ```makefile
  HOME_DIR=/path/to/home               # Home Back Up files directory of the Fortify SSC server
  FORTIFY_SSC_DIR=/path/to/fortify     # Binary files directory of the Fortify SSC server 
  ```

---

## 🧰 Usage

1. **Clone or download** this script to your Linux system.
2. Ensure a `.env` file exists in the same directory as the script.
3. Make the script executable:

   ```bash
   chmod +x tomcat11_installer.sh
   ```
4. Run the script:

   ```bash
   ./tomcat11_installer.sh
   ```

---

## 🧱 Components Used

* 🐚 **Bash** – Script execution environment
* 🐱 **Apache Tomcat 11.x** – Java application server
* 🛡️ **OpenText Application Security (Fortify SSC)** – Integration target for secure code analysis

---

## 🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. 
Use according to your organization’s internal deployment and licensing guidelines.
