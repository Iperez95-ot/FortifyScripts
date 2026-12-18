#!/bin/bash

# Script to pull from OneDrive the installation files for Fortify ScanCentral Client version xx.x  and install it following the README.txt on a Linux Server

# Can be executed (./script.sh) or sourced (source ./script.sh).
# When sourced, the installation runs in a subshell (so 'exit' and 'set -e' can't close the terminal)
# and the PATH and SCANCENTRAL_JAVA_HOME variables are then loaded into the current shell.
# Defines color codes for better terminal output readability
GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
CYAN="\e[36m"
RESET="\e[0m"

### Functions ###

# Function that performs the ScanCentral Client installation
scancentral_client_install() {
  # Exits immediately if a command exits with a non-zero status
  set -e

  # Loads the environment variables from the .env file located next to this script
  SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
  if [ -f "$SCRIPT_DIR/.env" ]; then
    set -a
    source "$SCRIPT_DIR/.env"
    set +a
  fi

  # Prints the first message
  echo -e "${CYAN}Proceeding to pull and install Fortify ScanCentral Client from OT-Latam OneDrive on the system at $(date)...${RESET}"

  echo ""

  # Prompts the user for the ScanCentral Client version
  echo -ne "${CYAN}Enter the Fortify ScanCentral Client version to pull and install (e.g: 23.2, 24.2, 24.4, 25.2, 25.4, 26.2, 26.4, etc): ${RESET}"

  read -r SCANCENTRAL_CLIENT_VERSION

  # Checks if the Fortify ScanCentral Client version is empty, if it is, prints an error message and exits the script with a non-zero status
  if [[ -z "$SCANCENTRAL_CLIENT_VERSION" ]]; then
      echo -e "${RED}Error: Fortify ScanCentral Client version cannot be empty.${RESET}"

      exit 1
  fi

  echo ""

  # Prompts the user for the ScanCentral Client usage (the README.txt has extra steps for Fortify On Premise only)
  echo -e "${CYAN}Select the ScanCentral Client usage:${RESET}"
  echo "  1) Fortify on Demand"
  echo "  2) Fortify On Premise (ScanCentral SAST Controller)"
  echo -ne "${CYAN}Enter your choice [1-2]: ${RESET}"
  read -r SCANCENTRAL_CLIENT_USAGE

  case "$SCANCENTRAL_CLIENT_USAGE" in
      1) 
          SCANCENTRAL_CLIENT_USAGE_NAME="Fortify on Demand" ;;
      2) 
          SCANCENTRAL_CLIENT_USAGE_NAME="Fortify On Premise" ;;
      *)
          echo -e "${RED}Error: Invalid choice '$SCANCENTRAL_CLIENT_USAGE'. Enter 1 or 2.${RESET}"
        
          exit 1
          ;;
  esac

  echo ""

  # Builds the Back Up and Installation directories based on the version provided by the user
  SCANCENTRAL_CLIENT_BACKUP_DIR="${SCANCENTRAL_CLIENT_BACKUP_BASE_DIR}/${SCANCENTRAL_CLIENT_VERSION}"
  SCANCENTRAL_CLIENT_INSTALLATION_DIR="${SCANCENTRAL_CLIENT_INSTALLATION_BASE_DIR}/${SCANCENTRAL_CLIENT_VERSION}"

  # Step 0: the installation path must contain no spaces
  if [[ "$SCANCENTRAL_CLIENT_INSTALLATION_DIR" =~ [[:space:]] ]]; then
      echo -e "${RED}Error: The installation path '$SCANCENTRAL_CLIENT_INSTALLATION_DIR' contains spaces (not supported by ScanCentral Client).${RESET}"
    
      exit 1
  fi

  # Prints the Back Up and Installation directories and the ScanCentral Client usage
  echo -e "${CYAN}ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION back up directory is: '$SCANCENTRAL_CLIENT_BACKUP_DIR'.${RESET}"
  echo -e "${CYAN}ScanCentral Client usage is: $SCANCENTRAL_CLIENT_USAGE_NAME.${RESET}"
  echo -e "${CYAN}ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION installation directory is: '$SCANCENTRAL_CLIENT_INSTALLATION_DIR'.${RESET}"

  echo ""

  # Checks if ScanCentral Client is already installed for this version
  if [[ -d "$SCANCENTRAL_CLIENT_INSTALLATION_DIR" && -n "$(ls -A "$SCANCENTRAL_CLIENT_INSTALLATION_DIR" 2>/dev/null)" ]]; then
      echo -e "${GREEN}ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION is already installed in '$SCANCENTRAL_CLIENT_INSTALLATION_DIR'.${RESET}"
    
      exit 0
  fi

  # Step 1: Creates the Back Up and Installation directories
  echo -e "${YELLOW}Creating the Back Up and Installation directories for ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION...${RESET}"

  mkdir -p "$SCANCENTRAL_CLIENT_BACKUP_DIR"
  mkdir -p "$SCANCENTRAL_CLIENT_INSTALLATION_DIR"

  echo ""

  # Step 2: Pulls the ScanCentral Client installation files from OneDrive
  echo -e "${YELLOW}Pulling ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION installation files from OneDrive to the Back Up directory...${RESET}"

  echo ""

  rclone copy "${ONEDRIVE_REMOTE_BASE_PATH}/${SCANCENTRAL_CLIENT_VERSION}/${ONEDRIVE_SCANCENTRAL_CLIENT_FOLDER}/" "$SCANCENTRAL_CLIENT_BACKUP_DIR" -P

  echo ""

  echo -e "${CYAN}Files on the ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION Back Up directory:${RESET}"
  find "$SCANCENTRAL_CLIENT_BACKUP_DIR" -type f -exec ls -lh {} +

  echo ""

  # Step 3: Locates the README.txt and the ScanCentral Client package
  README_FILE="$(find "$SCANCENTRAL_CLIENT_BACKUP_DIR" -type f -iname "README.txt" | head -n 1)"

  # Checks if README.txt exists, if it doesn't, prints an error message and exits the script with a non-zero status
  if [[ -z "$README_FILE" ]]; then
      echo -e "${RED}Error: README.txt not found in '$SCANCENTRAL_CLIENT_BACKUP_DIR'.${RESET}"
    
      exit 1
  fi

  echo -e "${CYAN}Installation instructions (README.txt):${RESET}"
  cat "$README_FILE"

  echo ""

  # Locates the ScanCentral Client directory (the one that contains bin/scancentral) in the Back Up directory
  SCANCENTRAL_CLIENT_SOURCE_BIN_FILE="$(find "$SCANCENTRAL_CLIENT_BACKUP_DIR" -type f -path "*/bin/scancentral" | head -n 1)"

  # Checks if bin/scancentral exists, if it doesn't, prints an error message and exits the script with a non-zero status
  if [[ -z "$SCANCENTRAL_CLIENT_SOURCE_BIN_FILE" ]]; then
      echo -e "${RED}Error: 'bin/scancentral' not found in '$SCANCENTRAL_CLIENT_BACKUP_DIR'.${RESET}"

      exit 1
  fi

  SCANCENTRAL_CLIENT_SOURCE_DIR="$(dirname "$(dirname "$SCANCENTRAL_CLIENT_SOURCE_BIN_FILE")")"

  # Step 4: Detects Java (README.txt step 3). ScanCentral Client requires Java 17 or later, used to set SCANCENTRAL_JAVA_HOME
  SCANCENTRAL_JAVA_HOME_PATH=""

  # Checks if Java is installed and if the version is 17 or later, if it is, 
  # sets SCANCENTRAL_JAVA_HOME_PATH to the Java home directory, otherwise prints a warning message
  if command -v java >/dev/null 2>&1; then
      # Defines the JAVA_BIN_REAL variable to hold the real path of the Java binary
      JAVA_BIN_REAL="$(readlink -f "$(command -v java)")"

      # Defines the JAVA_MAJOR variable to hold the major version of Java
      JAVA_MAJOR="$(java -version 2>&1 | head -n 1 | sed -E 's/.*"([0-9]+)(\.[0-9]+)*.*/\1/')"

      # Checks if the Java major version is 17 or later, if it is, sets SCANCENTRAL_JAVA_HOME_PATH to the Java home directory, 
      # otherwise prints a warning message
      if [[ "$JAVA_MAJOR" =~ ^[0-9]+$ && "$JAVA_MAJOR" -ge 17 ]]; then
          # Sets SCANCENTRAL_JAVA_HOME_PATH to the Java home directory (two levels up from the Java binary) 
          SCANCENTRAL_JAVA_HOME_PATH="$(dirname "$(dirname "$JAVA_BIN_REAL")")"

          echo -e "${CYAN}Java $JAVA_MAJOR detected at: '$SCANCENTRAL_JAVA_HOME_PATH'${RESET}"
      else
          echo -e "${YELLOW}Warning: The Java found in the PATH is version '$JAVA_MAJOR', ScanCentral Client requires Java 17 or later. Run '/opt/Scripts/JavaInstaller/17/java_17_installer.sh' and re-run this script.${RESET}"
      fi
  else
      echo -e "${RED}Warning: Java was not found in the PATH. ScanCentral Client requires Java 17 or later. Run '/opt/Scripts/JavaInstaller/17/java_17_installer.sh' and re-run this script.${RESET}"
  fi

  echo ""

  # Step 5: Copies the ScanCentral Client files from the Back Up directory to the Installation directory (README.txt step 1, no extraction needed)
  echo -e "${YELLOW}Copying ScanCentral Client files from '$SCANCENTRAL_CLIENT_SOURCE_DIR' to '$SCANCENTRAL_CLIENT_INSTALLATION_DIR'...${RESET}"

  cp -a "$SCANCENTRAL_CLIENT_SOURCE_DIR"/. "$SCANCENTRAL_CLIENT_INSTALLATION_DIR"/
  SCANCENTRAL_CLIENT_HOME_DIR="$SCANCENTRAL_CLIENT_INSTALLATION_DIR"
  SCANCENTRAL_CLIENT_BIN_DIR="$SCANCENTRAL_CLIENT_HOME_DIR/bin"
  SCANCENTRAL_CLIENT_BIN_FILE="$SCANCENTRAL_CLIENT_BIN_DIR/scancentral"
  chmod +x "$SCANCENTRAL_CLIENT_BIN_DIR"/*

  echo ""

  # Step 6: Adds bin to the PATH and sets SCANCENTRAL_JAVA_HOME for all users (README.txt steps 2 and 4)
  echo -e "${YELLOW}Configuring the PATH and SCANCENTRAL_JAVA_HOME through '$SCANCENTRAL_CLIENT_PROFILE_FILE'...${RESET}"
  {
      echo "# Fortify ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION"
      echo "export PATH=\"$SCANCENTRAL_CLIENT_BIN_DIR:\$PATH\""
    
      if [[ -n "$SCANCENTRAL_JAVA_HOME_PATH" ]]; then
          echo "export SCANCENTRAL_JAVA_HOME=\"$SCANCENTRAL_JAVA_HOME_PATH\""
          echo "export PATH=\"\$SCANCENTRAL_JAVA_HOME/bin:\$PATH\""
      fi
  } > "$SCANCENTRAL_CLIENT_PROFILE_FILE"

  # Creates the 'scancentral' wrapper in a directory that is already in the PATH (e.g: /usr/local/bin),
  # so the command works right away in the current shell without opening a new one or sourcing the profile file
  echo -e "${YELLOW}Creating the 'scancentral' command wrapper '$SCANCENTRAL_CLIENT_WRAPPER_FILE'...${RESET}"
  {
      echo "#!/bin/bash"
      echo "# Fortify ScanCentral Client version $SCANCENTRAL_CLIENT_VERSION wrapper (created by fortify_scancentral_client_installer.sh)"
      if [[ -n "$SCANCENTRAL_JAVA_HOME_PATH" ]]; then
          echo "export SCANCENTRAL_JAVA_HOME=\"\${SCANCENTRAL_JAVA_HOME:-$SCANCENTRAL_JAVA_HOME_PATH}\""
      fi
      echo "exec \"$SCANCENTRAL_CLIENT_BIN_FILE\" \"\$@\""
  } > "$SCANCENTRAL_CLIENT_WRAPPER_FILE"
  chmod 755 "$SCANCENTRAL_CLIENT_WRAPPER_FILE"

  # Clears the shell command cache so the new 'scancentral' command is found
  hash -r

  echo ""

  # Step 7: Fortify On Premise only, sets the client_auth_token in client.properties (README.txt steps 5 to 7)
  if [[ "$SCANCENTRAL_CLIENT_USAGE" == "2" ]]; then
      CLIENT_PROPERTIES_FILE="$SCANCENTRAL_CLIENT_HOME_DIR/Core/config/client.properties"
    
      if [[ ! -f "$CLIENT_PROPERTIES_FILE" ]]; then
          echo -e "${RED}Error: '$CLIENT_PROPERTIES_FILE' not found.${RESET}"
          exit 1
      fi
    
      echo -e "${CYAN}The client_auth_token must match the one set on the Controller (config.properties).${RESET}"
    
      echo -ne "${CYAN}Enter the client_auth_token (input hidden, leave empty to set it later in '$CLIENT_PROPERTIES_FILE'): ${RESET}"
    
      read -rs SCANCENTRAL_CLIENT_AUTH_TOKEN
    
      echo ""
    
      if [[ -n "$SCANCENTRAL_CLIENT_AUTH_TOKEN" ]]; then
          # Escapes characters that are special in the sed replacement
          ESCAPED_TOKEN="$(printf '%s' "$SCANCENTRAL_CLIENT_AUTH_TOKEN" | sed -e 's/[\\&|]/\\&/g')"
          if grep -Eq '^[[:space:]]*#?[[:space:]]*client_auth_token[[:space:]]*=' "$CLIENT_PROPERTIES_FILE"; then
              sed -i -E "s|^[[:space:]]*#?[[:space:]]*client_auth_token[[:space:]]*=.*|client_auth_token=${ESCAPED_TOKEN}|" "$CLIENT_PROPERTIES_FILE"
          else
              printf 'client_auth_token=%s\n' "$SCANCENTRAL_CLIENT_AUTH_TOKEN" >> "$CLIENT_PROPERTIES_FILE"
          fi
          chmod 600 "$CLIENT_PROPERTIES_FILE"

          echo -e "${GREEN}client_auth_token set in '$CLIENT_PROPERTIES_FILE'.${RESET}"
      else
          echo -e "${YELLOW}client_auth_token not set. Edit '$CLIENT_PROPERTIES_FILE' before using the client with the Controller.${RESET}"
      fi
  else
      echo -e "${CYAN}Fortify on Demand selected: client.properties configuration is not required.${RESET}"
  fi

  echo ""

  # Step 8: Verifies the installation
  echo -e "${YELLOW}Verifying the ScanCentral Client installation...${RESET}"

  echo ""
  
  (
      [[ -n "$SCANCENTRAL_JAVA_HOME_PATH" ]] && export SCANCENTRAL_JAVA_HOME="$SCANCENTRAL_JAVA_HOME_PATH" PATH="$SCANCENTRAL_JAVA_HOME_PATH/bin:$PATH"
      "$SCANCENTRAL_CLIENT_BIN_FILE" -h >/dev/null 2>&1
  ) && echo -e "${GREEN}ScanCentral Client responds correctly.${RESET}" \
    || echo -e "${YELLOW}Warning: 'scancentral -h' failed. Check Java 17 or later and the README.txt.${RESET}"

  echo ""

  echo -e "${GREEN}Execution completed successfully!${RESET}"
}

### Main Program ###

# Checks if the script is being sourced or executed, and handles the installation accordingly
if [[ "${BASH_SOURCE[0]}" != "${0}" ]]; then
    # Sourced: runs the installation in a subshell (so 'exit' and 'set -e' can't close the terminal)
    ( scancentral_client_install )

    # Captures the return code of the installation and reads the profile file path from the .env file
    SCANCENTRAL_INSTALL_RC=$?
    SCANCENTRAL_PROFILE_FILE="$( set -a; source "$(dirname "${BASH_SOURCE[0]}")/.env" >/dev/null 2>&1; echo "$SCANCENTRAL_CLIENT_PROFILE_FILE" )"

    # Checks if the installation was successful and if the profile file exists, then sources it to make 'scancentral' available in the current shell
    if [[ $SCANCENTRAL_INSTALL_RC -eq 0 && -f "$SCANCENTRAL_PROFILE_FILE" ]]; then
        source "$SCANCENTRAL_PROFILE_FILE"

        echo -e "${CYAN}ScanCentral Client is now available in the current shell: $(command -v scancentral)${RESET}"

        echo ""
    fi

    # Unsets the function, the profile file and the color variables to avoid polluting the current shell environment
    unset -f scancentral_client_install
    unset SCANCENTRAL_PROFILE_FILE GREEN YELLOW RED CYAN RESET

    # Returns the installation return code to the parent shell
    return $SCANCENTRAL_INSTALL_RC
else
    # Executed: 'scancentral' is available right away through the wrapper in the PATH (e.g: /usr/local/bin)
    scancentral_client_install
fi
