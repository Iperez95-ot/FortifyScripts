[![Ask DeepWiki](https://deepwiki.com/badge.svg)](https://deepwiki.com/Iperez95-ot/FortifyScripts)
# <img width="25" height="25" alt="image" src="https://github.com/user-attachments/assets/d10482ad-8bff-452f-a65f-9882c5bceed3" /> FortifyScripts

A collection of automation scripts designed to simplify and optimize the **installation and upgrade** tasks across all **Fortify On-Premise Components** of **OpenText Application Security**, including:

- <img width="25" height="25" alt="image" src="https://miro.medium.com/v2/resize:fit:560/format:webp/1*NRgojJ9tSeFuPPTkEWRDPA.png" /> **OpenText Application Security (Fortify Software Security Center (SSC))**.
- <img width="25" height="25" alt="image" src="https://cdn-1.webcatalog.io/catalog/opentext/opentext-icon-filled-256.png?v=1714775350456" /> **OpenText Static Application Security Testing (Fortify Static Code Analyzer (SCA)**.
- <img width="25" height="25" alt="image" src="https://i.imgur.com/Vx1rD6V.jpeg" /> **OpenText Dynamic Application Security Testing (Fortify WebInspect)**.
- <img width="25" height="25" alt="image" src="https://images.seeklogo.com/logo-png/50/1/fortify-logo-png_seeklogo-506898.png" /> **OpenText Fortify ScanCentral Controller (SAST & DAST)**.
- <img width="25" height="25" alt="image" src="https://cdn-1.webcatalog.io/catalog/opentext/opentext-icon-filled-256.png?v=1714775350456" /> **OpenText Application Security Tools (Fortify Tools)**.

## ⚡ Overview

These scripts automate key DevSecOps and infrastructure activities such as:

- <img width="25" height="25" alt="image" src="https://cdn-icons-png.flaticon.com/512/226/226777.png" /> **Installing Java** (any version required for the Fortify release version you are going to install/upgrade).
- <img width="35" height="35" alt="image" src="https://miro.medium.com/v2/resize:fit:606/format:webp/1*nViWw5hFgS7l3vu1RkO3YA.png" /> Helm **Installing Helm** (latest version).
- <img width="25" height="25" alt="image" src="https://uxwing.com/wp-content/themes/uxwing/download/editing-user-action/padlock-icon.png" /> **Installing, configuring (Service, SSL & memory) for Apache Tomcat (9 or 10)** for Fortify SSC deploy on it.
- <img width="25" height="25" alt="image" src="https://www.citypng.com/public/uploads/preview/hd-mysql-dolphin-logo-sign-symbol-png-701751694771793vkktlflenp.png" /> **Installing MySQL 8.0 Client** on a Linux system.
- <img width="25" height="25" alt="image" src="https://www.citypng.com/public/uploads/preview/hd-mysql-dolphin-logo-sign-symbol-png-701751694771793vkktlflenp.png" /> **Creating a MySQL Server Docker Container** to host the **Fortify SSC database**.
- <img width="25" height="25" alt="image" src="https://yt3.googleusercontent.com/ytc/AIdro_nXujKqUIcKJQKDqYDtXTrxZScdk8WajwZk1aMNtkxPcAg=s160-c-k-c0x00ffffff-no-rj" /> **Creating an OpenText eDirectory Docker Container** for **LDAP authentication to Fortify SSC**.
- <img width="25" height="25" alt="image" src="https://cdn.jsdelivr.net/gh/homarr-labs/dashboard-icons/svg/swagger.svg" /> **Creating an OpenText eDirectory API Docker Containers** providing **API REST and LDAP endpoints to the eDirectory Docker Container**.
- <img width="25" height="25" alt="image" src="https://yt3.googleusercontent.com/ytc/AIdro_nXujKqUIcKJQKDqYDtXTrxZScdk8WajwZk1aMNtkxPcAg=s160-c-k-c0x00ffffff-no-rj" /> **Creating an OpenText IdentityConsole Docker Container** to manage **directory data of the eDirectory Docker Container**.
- <img width="35" height="25" alt="image" src="https://1000logos.net/wp-content/uploads/2023/01/OneDrive-logo.png" /> **Pulling the binary installation files from an OneDrive backup Sharepoint** from Fortfy SSC, eDirectory and IdentityConsole.
- <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/353659/docker-icon.svg" /> **Deploying a Private Docker Registry** to storage Fortify Lab server related Docker Images.
  - [FrontEnd (Joxit UI)](https://github.com/Joxit/docker-registry-ui)  
  - [BackEnd (Docker Hub Registry)](https://hub.docker.com/_/registry)
- <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/353659/docker-icon.svg" /> **Pulling all Fortify Docker Images** from **Fortify Docker Hub** into the **Private Docker Registry**.
- <img width="25" height="25" alt="image" src="https://github.com/user-attachments/assets/d10482ad-8bff-452f-a65f-9882c5bceed3" /> **Installing Fortify Command Line Interface (FCLI)** latest version in a Linux system.
- <img width="25" height="25" alt="image" src="https://github.com/debricked/cli/blob/main/assets/CLI_logo_1024.png" /> **Installing/updating Debricked CLI** (latest version) on a Linux system.
- <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/295412/development-web-development.svg" /> **Installing Dev Tools** (compilers, programming languages, databases, Android SDK, Terraform, Docker, build tools, and frameworks) on a Linux system.
- <img width="25" height="25" alt="image" src="https://upload.wikimedia.org/wikipedia/commons/7/7d/Microsoft_.NET_logo.svg?utm_source=en.wikipedia.org&utm_campaign=index&utm_content=original" /> **Installing .NET (6 Runtime, 8 SDK, or 10 SDK)** and creating the **Fortify SCA / OpenText Static Application Security Testing & OpenText Application Security Tools** backup and installation directories.
- <img width="25" height="25" alt="image" src="https://www.iconsdb.com/icons/preview/green/link-xxl.png" /> **Configuring global symlinks** in `/usr/local/bin` for **Fortify SCA / OpenText Static Application Security Testing & OpenText Application Security Tools**.
- <img width="35" height="25" alt="image" src="https://1000logos.net/wp-content/uploads/2023/01/OneDrive-logo.png" /> **Pulling Fortify SCA / OpenText Static Application Security Testing & Tools** On-Premise standalone installation files from **OneDrive**.
- <img width="25" height="25" alt="image" src="https://uxwing.com/wp-content/themes/uxwing/download/editing-user-action/padlock-icon.png" /> **Applying the Fortify SSC SSL Certificate** to the **Fortify SCA / OpenText Static Application Security Testing & OpenText Application Security Tools Java Keystores (`cacerts`)** and the Linux system CA trust store.
- <img width="25" height="25" alt="image" src="https://www.nicepng.com/png/full/13-131840_test-tubes-laboratory-tube-computer-icons-beaker-test.png" /> **Setting up insecure sample projects** (Fortify `basic`/`advanced` samples and vulnerable GitHub repositories) for **Fortify SCA & Debricked** testing.
- <img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/353659/docker-icon.svg" /> **Deploying Fortify ScanCentral SAST Controller (SCC SAST)** in a **Docker Container**.

---

## 📌 Prerequisites

Before using the scripts, ensure you have:

- 🖥️ A **fully functional Linux Server** with:
  - 🌐 **Internet connection**.
  - 📺 **Graphical User Interface (GUI)**.
  - 🔑 **SSH access**.
- 🌍 Any **web browser** installed.
- 🐳 **Docker** properly installed and running.

---

## 🔗 Useful Resources

- [<img width="25" height="25" alt="image" src="https://miro.medium.com/v2/resize:fit:560/format:webp/1*NRgojJ9tSeFuPPTkEWRDPA.png" /> OpenText Application Security (Fortify Software Security Center (SSC) MicroFocus documentation](https://www.microfocus.com/es-es/documentation/fortify-software-security-center/)
- [<img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> OpenText Application Security (Fortify Software Security Center (SSC) OpenText documentation](https://docs.microfocus.com/doc/2405/26.4/home)
- <img width="25" height="25" alt="OpenText" src="https://cdn-1.webcatalog.io/catalog/opentext/opentext-icon-filled-256.png?v=1714775350456" /> [OpenText Static Application Security Testing (Fortify Static Code Analyzer (SCA) & Tools) MicroFocus documentation](https://www.microfocus.com/es-es/documentation/fortify-static-code-analyzer-and-tools/)
- <img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> [OpenText Fortify SAST documentation](https://docs.microfocus.com/doc/2263/26.4/home)
- [<img width="25" height="25" alt="image" src="https://fortify.github.io/fcli/img/mf_fortify_bluesquare_logo.svg" /> Fortify Command Line Interface (FCLI) – GitHub Repository](https://github.com/fortify/fcli)
- <img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> [Fortify Code Security Extension OpenText documentation](https://docs.microfocus.com/doc/2625/26.4.1/home)
- <img width="25" height="25" alt="OpenText" src="https://cdn-1.webcatalog.io/catalog/opentext/opentext-icon-filled-256.png?v=1714775350456" /> [Fortify Audit Workbench OpenText documentation](https://docs.microfocus.com/doc/2456/26.4.0/home)
- <img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> [Fortify On Demand (FOD) OpenText documentation](https://docs.microfocus.com/doc/2197/26.4/home)
- [<img width="25" height="25" alt="image" src="https://www.svgrepo.com/show/353659/docker-icon.svg" /> Docker Hub – Fortify Images](https://hub.docker.com/orgs/fortifydocker/repositories)
- [<img width="25" height="25" alt="image" src="https://companieslogo.com/img/orig/MFGP-1d9cbb74.png?t=1720244492" /> NetIQ eDirectory documentation](https://www.netiq.com/documentation/edirectory/)
- [<img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> OpenText eDirectory documentation](https://docs.microfocus.com/doc/40/25.4/home)
- [<img width="25" height="25" alt="image" src="https://companieslogo.com/img/orig/MFGP-1d9cbb74.png?t=1720244492" /> NetIQ IdentityConsole documentation](https://www.netiq.com/documentation/identity-console/)
- [<img width="25" height="25" alt="image" src="https://fortifyvsts.gallerycdn.vsassets.io/extensions/fortifyvsts/fortify-code-security/26.4.0/1789578007495/Microsoft.VisualStudio.Services.Icons.Default" /> OpenText IdentityConsole documentation](https://docs.microfocus.com/doc/29/25.4/home)

---

## 🤝 Support

💬 For general assistance, please contact me at 📩 [my email](mailto:iperez@ot-latam.com) to get tips and tricks from Fortify and usage of the scripts.
 
- 🆘 OpenText/OT-Latam customers can contact our [support team](https://portal.microfocus.com) for questions, enhancement requests and bug reports.
- 🙋 You can also raise questions and issues through your OpenText/OT-Latam Fortify representative like Customer Success Manager or Technical Account Manager if applicable.
- 🧭 You may also consider raising questions or issues through the [GitHub Issues page](https://github.com/Iperez95-ot/FortifyScripts/issues) (if available for this repository), providing public visibility and allowing anyone (including all contributors) to review and comment on your question or issue. Note that this requires a GitHub account, and given public visibility, you should refrain from posting any confidential data through this channel. 

---

🧾 License

This repository is intended for internal automation and integration use with OpenText Fortify products.
Ensure compliance with your organization’s licensing and security policies.

---

🛠️ Maintained by Ignacio Perez Civeira – OT-Latam Support/Consultant Engineer
