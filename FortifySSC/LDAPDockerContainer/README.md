# <img width="25" height="25" alt="image" src="https://yt3.googleusercontent.com/ytc/AIdro_nXujKqUIcKJQKDqYDtXTrxZScdk8WajwZk1aMNtkxPcAg=s160-c-k-c0x00ffffff-no-rj" /> LDAPDockerContainer (eDirectory, eDirectory API and IdentityConsole Docker Containers)

This project contains all the resources and automation scripts required to set up, manage, and configure **LDAP services** (including **eDirectory Application**, **eDirectory API** and **Identity Console**) within Docker containers for integration with **Fortify SSC** and related systems.

---

## ⚙️ Features

* Automated retrieval of Docker installation files from a remote repository.
* Containerized **eDirectory Application** and **eDirectory API** deployment for LDAP management.
* **Identity Console** setup for LDAP administration.
* Modular structure with separate management and installation components.

---

## 📂 Directory Structure

```
LDAPDockerContainer/                                                        
├── DockerInstallationFilesPull/                                            # Directory of the eDirectory and IdentityConsole Docker installation binary files pull script.
│   ├── .env                                                                # Environment variables file used by the binary files pull script.
│   └── edirectory_identityconsole_one_drive_installation_files_pull.sh     # Script to pull eDirectory, eDirectory API, and IdentityConsole Docker installation binary files from OT OneDrive.
├── EDirectory/                                                             # Directory of the configuration and scripts for setting up the eDirectory application container.
│   └── 9.3.1/ | 9.3.2/ | 9.3.3/                                            # Version directory of the eDirectory application container to be deployed.
│       ├── certificates/                                                   # SSL/TLS self-signed certificates for secure HTTPS access to the eDirectory container.
│       └── docker_management_scripts/                                      # Shell scripts directory to build and destroy the eDirectory application container.
│           ├── builder/                                                    # Build script directory (eDirectory).
│           │   ├── .env                                                    # Environment variables file used by the build script (eDirectory).
│           │   └── edirectory_docker_container_builder.sh                  # Script that builds the eDirectory application container.
│           └── destroyer/                                                  # Destroy script directory (eDirectory).
│               ├── .env                                                    # Environment variables file used by the destroy script (eDirectory).
│               └── edirectory_docker_container_destroyer.sh                # Script that destroys the eDirectory application container.
├── EDirectoryAPI/                                                          # Directory of the configuration and scripts for deploying and interacting with the eDirectory API containers.
│   ├── 25.2/ | 25.4/ | 26.1/                                               # Version directory of the eDirectory API containers to be deployed.
│   │   ├── docker_management_scripts/                                      # Shell scripts directory to build and destroy the eDirectory API containers.
│   │   │   ├── builder/                                                    # Build script directory (eDirectory API).
│   │   │   │   ├── .env                                                    # Environment variables file used by the build script (eDirectory API).
│   │   │   │   └── edirectory_api_docker_container_builder.sh              # Script that builds the eDirectory API containers.
│   │   │   └── destroyer/                                                  # Destroy script directory (eDirectory API).
│   │   │       ├── .env                                                    # Environment variables file used by the destroy script (eDirectory API).
│   │   │       └── edirectory_api_docker_container_destroyer.sh            # Script that destroys the eDirectory API containers.
│   │   └── required_files/                                                 # Directory of the configuration and SSL files required for deploying the eDirectory API containers.
│   │       ├── edirapi.yaml                                                # YAML file to generate the eDirectory API Swagger UI documentation.
│   │       └── swagger_ssl.conf                                            # SSL/TLS Nginx configuration file for the eDirectory API Swagger UI container.
│   └── edir_api_scripts/                                                   # Directory of the Python scripts to interact with the eDirectory API endpoints.
│       └── eDirectoryUsersGroupsCreation/                                  # Directory of the Python script to create users and groups in LDAP eDirectory via the eDirectory API.
│           ├── input/                                                      # Input directory containing the data of the users and groups to be added to LDAP eDirectory.
│           │   ├── eDirectoryUsersToAdd.txt                                # Users to be added input file.
│           │   └── eDirectoryGroupsToAdd.txt                               # Groups to be added input file.
│           ├── logs/                                                       # Logs directory containing the logs of the script execution.
│           │   ├── edir_ldap_session_creation.log                          # Session creation log file.
│           │   ├── edir_ldap_token_creation.log                            # Token creation log file.
│           │   ├── edir_ldap_users_creation.log                            # Users creation log file.
│           │   ├── edir_ldap_groups_creation.log                           # Groups creation log file.
│           │   └── edir_ldap_session_deletion.log                          # Session deletion log file.
│           ├── .env                                                        # Environment variables file used by the Python script (eDirectoryUsersGroupsCreation).
│           └── eDirectoryUsersGroupsCreation.py                            # Python script that creates users and groups via the eDirectory API endpoints.
└── IdentityConsole/                                                        # Directory of the configuration and scripts for deploying the IdentityConsole container.
│   └── 25.2/ | 25.4/ | 26.1/                                               # Version directory of the IdentityConsole application container to be deployed.
│       ├── certificates/                                                   # SSL/TLS self-signed certificates for secure HTTPS access to the IdentityConsole container.
│       └── docker_management_scripts/                                      # Shell scripts directory to build and destroy the IdentityConsole container.
│           ├── builder/                                                    # Build script directory (IdentityConsole).
│           │   ├── .env                                                    # Environment variables file used by the build script (IdentityConsole).
│           │   └── identityconsole_docker_container_builder.sh             # Script that builds the IdentityConsole container.
│           └── destroyer/                                                  # Destroy script directory (IdentityConsole).
│               ├── .env                                                    # Environment variables file used by the destroy script (IdentityConsole).
│               └── identityconsole_docker_container_destroyer.sh           # Script that destroys the IdentityConsole container.
└────────────────────────────────────────────────────────────────
```

---

## 🚀 Usage Overview

1. Navigate to the desired component folder (e.g., `EDirectory`, `IdentityConsole` or `EDirectory API`) and choose the version you want to deploy on a container.
2. Review and adjust the `.env` file if present to fit your environment.
3. Run the corresponding setup or management script (e.g., `builder` or `destroyer` script) with:
   ```bash
   ./<script_name>.sh
   ```
4. Follow the terminal output for configuration and deployment progress.
5. Deploy the Docker Containers of the Identity and Access Management components in the following order:
   - **OpenText eDirectory (NetIQ) Application**.
   - **OpenText Identity Console (NetIQ) Application**.
   - **OpenText eDirectory (NetIQ) API (BackEnd & Swagger UI Documentation)**.

6. Run the deployment scripts in the following order:
   ```makefile
   flow:
	   edirectory_build_script -> identityconsole_build_script -> edirectory_api_build_script
   ```
7. Run the destory scripts in the following order:
   ```makefile
   flow:
	   edirectory_api_destroy_script -> indentityconsole_destroy_script -> edirectory_destroy_script
   ```

---

## 🧩 Components

* **DockerInstallationFilesPull** → Automates the retrieval of all required LDAP Docker images and resources.
* **EDirectory** → Manages the OpenText eDirectory LDAP instance configuration.
*  **EDirectoryAPI** → Manages the OpenText eDirectory API instance configuration.
* **IdentityConsole** → Provides a web-based LDAP administration interface.

---

## 📝 Notes

* Ensure Docker and Docker Compose are installed and properly configured on the host system before running any scripts.
* Certificates, credentials, and environment variables should be configured **at the discretion of each user** to match security policies.

---

## 🧾 License

This project is part of the 💻 FortifyScripts Utilities suite. 
Use according to your organization’s internal deployment and licensing guidelines.

