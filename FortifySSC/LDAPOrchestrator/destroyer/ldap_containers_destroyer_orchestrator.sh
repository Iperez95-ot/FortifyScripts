#!/bin/bash

# Script that Orchestrates the Destruction of the LDAP services (eDirectory API, IdentityConsole and eDirectory Application)
# versions 25.2, 25.4, 26.1 and beyond deployed for OpenText Application Security (Fortify Software Security Center)
# The services are destroyed in the reverse order in which they were deployed by the builder orchestrator

# Exits immediately if a command exits with a non-zero status
set -e

# Defines color codes for better terminal output readability
GREEN="\e[32m"
YELLOW="\e[33m"
RED="\e[31m"
CYAN="\e[36m"
RESET="\e[0m"

# Loads the environment variables from the .env file
# Checks if the file named .env exists in the current directory
if [ -f .env ]; then
  set -a
  source .env
  set +a
fi 

# Sets the pipefail option to ensure that the script fails if any command in a pipeline fails
set -o pipefail

# Prints the first message
echo -e "${CYAN}Proceeding to destroy the LDAP services on the system at $(date)...${RESET}"

echo ""

# Prompts the user for the eDirectory version
echo -ne "${CYAN}Enter the eDirectory to Destroy on the Linux System (e.g: 9.3.1, 9.3.2, 9.3.3, etc): ${RESET}"
    
read -r EDIRECTORY_VERSION    # eDirectory version to be destroyed

# Checks if the eDirectory version is empty, if it is, prints an error message and exits the script with a non-zero status
if [[ -z "$EDIRECTORY_VERSION" ]]; then
    echo -e "${RED}Error: eDirectory version cannot be empty.${RESET}"

    exit 1
fi

echo ""

# Prompts the user for the IdentityConsole version
echo -ne "${CYAN}Enter the IdentityConsole to Destroy on the Linux System (e.g: 25.2, 25.4, 26.1, etc): ${RESET}"
    
read -r IDENTITYCONSOLE_VERSION    # IdentityConsole and eDirectory API version to be destroyed

# Checks if the IdentityConsole version is empty, if it is, prints an error message and exits the script with a non-zero status
if [[ -z "$IDENTITYCONSOLE_VERSION" ]]; then
    echo -e "${RED}Error: IdentityConsole version cannot be empty.${RESET}"

    exit 1
fi

echo ""

# Step 0: Checks if the script is running as root
echo -e "${YELLOW}Checking if the script is running as root...${RESET}"

echo ""

# Checks if the script is run as root (EUID 0). If not, 
# it prints an error message and exits with a non-zero status
if [[ $EUID -ne 0 ]]; then
   echo -e "${RED}[ERROR] This script needs root privileges (sudo or root user).${RESET}"

   exit 1
fi

# Asks the user to confirm the destruction, since the eDirectory Docker volume (LDAP data) will be permanently deleted
echo -e "${RED}WARNING: This will stop and remove the eDirectory API '$IDENTITYCONSOLE_VERSION', IdentityConsole '$IDENTITYCONSOLE_VERSION' and eDirectory '$EDIRECTORY_VERSION' containers,${RESET}"
echo -e "${RED}their certificates and static ip routes, and the eDirectory Docker volume (all the LDAP data will be lost).${RESET}"

echo ""

echo -ne "${CYAN}Type 'yes' to continue: ${RESET}"

read -r CONFIRMATION    # User confirmation to proceed with the destruction

# Checks if the user typed 'yes', if not, prints a message and exits the script without destroying anything
if [[ "$CONFIRMATION" != "yes" ]]; then
    echo -e "${YELLOW}Destruction cancelled by the user. Nothing was removed.${RESET}"

    exit 0
fi

echo ""

# Creates the log file and redirects stdout and stderr to it
mkdir -p "$(dirname "$LOG_FILE")" # Creates the directory for the log file if it doesn't exist
touch "$LOG_FILE"  # Creates the log file if it doesn't exist
exec > >(tee -i "$LOG_FILE") 2>&1 # Redirects stdout and stderr to the log file while also displaying it in the terminal

# Functions # 

# Function to log messages with timestamps
log() {
    echo -e "[$(date +'%Y-%m-%d %H:%M:%S')] $1"
}

# Function to execute a destruction step
execute_step() {
    # Defines the parameters of the function
    local step_num="$1"
    local step_name="$2"
    local folder="$3"
    local script_name="$4" # Optional: If not provided, the function will look for any .sh or .py file in the folder

    echo -e "${CYAN}======================================================================${RESET}"
    log "${CYAN}[Step $step_num] $step_name${RESET}"
    echo -e "${CYAN}======================================================================${RESET}"

    echo ""

    # Defines the target directory based on the base directory and the folder name
    local target_dir="$BASE_DIR/$folder"

    # Checks if the target directory exists
    if [[ ! -d "$target_dir" ]]; then
        log "${RED}[ERROR] The directory '$target_dir' does not exist${RESET}"

        # Returns 1 to indicate an error
        return 1
    fi

    # Defines the target script variable to hold the path of the script to be executed
    local target_script=""

    # Checks if a specific script name is provided
    if [[ -n "$script_name" ]]; then
        target_script="$target_dir/$script_name"

    # If no specific script name is provided, look for any .sh or .py file
    else
        # Finds the first .sh or .py file in the target directory
        target_script=$(find "$target_dir" -maxdepth 1 \( -name "*.sh" -o -name "*.py" \) -print -quit)
    fi

    # Checks if the target script exists and is a file
    if [[ -z "$target_script" || ! -f "$target_script" ]]; then
        log "${RED}[ERROR] Couldn't find any .sh or .py script in '$target_dir' directory${RESET}"

        # Returns 1 to indicate an error 
        return 1
    fi

    # Logs the script that is being executed
    log "${YELLOW}Executing the script:${RESET} '$target_script'"

    echo ""

    # Executes the target script in a subshell
    (
        cd "$target_dir" || exit 1

        case "$target_script" in
            *.sh)
                bash "./$(basename "$target_script")"
                ;;
            *.py)
                python3 "./$(basename "$target_script")"
                ;;
            *)
                log "${RED}[ERROR] Unsupported script type: $target_script${RESET}"
                exit 1
                ;;
        esac
    )

    # Captures the exit status of the executed script
    local status=$?

    # Checks if the executed script returned a non-zero status
    if [[ $status -ne 0 ]]; then
        log "${RED}[FAILED] The step $step_num ($step_name) failed with error code: $status.${RESET}"

        echo ""

        exit "$status"
    fi

    echo ""

    log "${GREEN}[OK] The step $step_num ($step_name) completed successfully.${RESET}"

    echo ""
}

# Main Program

# Execution of the destruction steps of the LDAP services
# Logs the start of the automated destruction process
log "${CYAN}Starting the automated destruction of the LDAP services (IdentityConsole/eDirectory API '$IDENTITYCONSOLE_VERSION', eDirectory '$EDIRECTORY_VERSION')...${RESET}"

echo ""

# logs the location of the log file for the destruction process
log "Log saved to: '$LOG_FILE'"

echo ""

# Step 1: eDirectory API destruction (eDirectory API and Swagger containers)
log "${YELLOW}Destroying eDirectory API version '$IDENTITYCONSOLE_VERSION'...${RESET}"

echo ""

execute_step 1 "eDirectory API Destruction" "LDAPDockerContainer/EDirectoryAPI/${IDENTITYCONSOLE_VERSION}/docker_management_scripts/destroyer" "edirectory_api_docker_container_destroyer.sh"

# Step 2: IdentityConsole Application destruction
log "${YELLOW}Destroying IdentityConsole Application version '$IDENTITYCONSOLE_VERSION'...${RESET}"

echo ""

execute_step 2 "IdentityConsole Application Destruction" "LDAPDockerContainer/IdentityConsole/${IDENTITYCONSOLE_VERSION}/docker_management_scripts/destroyer" "identityconsole_docker_container_destroyer.sh"

# Step 3: eDirectory Application destruction (container, certificates, static ip routes and Docker volume)
log "${YELLOW}Destroying eDirectory Application version '$EDIRECTORY_VERSION'...${RESET}"

echo ""

execute_step 3 "eDirectory Application Destruction" "LDAPDockerContainer/EDirectory/${EDIRECTORY_VERSION}/docker_management_scripts/destroyer" "edirectory_docker_container_destroyer.sh"

echo -e "${GREEN}======================================================================${RESET}"
log "${GREEN}[OK] LDAP services destroyed successfully!${RESET}"
echo -e "${GREEN}======================================================================${RESET}"

echo ""

# Prints the final message
echo -e "${GREEN}Execution completed successfully!${RESET}"
