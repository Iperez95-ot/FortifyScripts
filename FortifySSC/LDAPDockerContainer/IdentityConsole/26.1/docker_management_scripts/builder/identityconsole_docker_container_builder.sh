#!/bin/bash

# Script that builds a Docker Container for IdentityConsole version 26.1 with a network in a linux system

# Exits immediately if a command exits with a non-zero status
#set -e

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

# Function to check the success of the last executed command
# Takes an error message as an argument and exits the script if the command failed
check_success() {
    local exit_code=$1
    local message=$2
    if [ $exit_code -ne 0 ]; then
        echo -e "${RED}Error: $message\e${RESET}"                                                # Prints the error message in red
        exit $exit_code                                                                          # Exits the script with the captured failure status
    fi
}

# Function that lists the local Docker Images of a repository (Original Patch and patches) and lets the user select which one to use
# Parameters: image name, default tag (Original Patch), name of the variable that receives the selected tag
select_image_tag() {
    local image_name="$1"
    local default_tag="$2"
    local result_var="$3"
    local tags=()
    local choice=""
    local i=0
    local label=""
    local default_index=1

    mapfile -t tags < <(docker images "$image_name" --format '{{.Tag}}' | grep -v '<none>' | sort -V -u)

    if (( ${#tags[@]} == 0 )); then
        echo -e "${RED}Error: No local Docker Images found for '$image_name'. Run the OneDrive files pull script first.${RESET}"

        exit 1
    fi

    echo -e "${CYAN}Local Docker Images available for '$image_name':${RESET}"

    for i in "${!tags[@]}"; do
        label=""

        if [[ "${tags[$i]}" == "$default_tag" ]]; then
            label=" (Original Patch)"
            default_index=$(( i + 1 ))
        fi

        echo "  $(( i + 1 ))) $image_name:${tags[$i]}${label}"
    done

    echo -ne "${CYAN}Select the image to use [1-${#tags[@]}] (Default: ${default_index}): ${RESET}"

    read -r choice

    if [[ -z "$choice" ]]; then
        choice=$default_index
    fi

    if ! [[ "$choice" =~ ^[0-9]+$ ]] || (( choice < 1 || choice > ${#tags[@]} )); then
        echo -e "${RED}Error: Invalid selection '$choice'.${RESET}"

        exit 1
    fi

    printf -v "$result_var" '%s' "${tags[$(( choice - 1 ))]}"

    echo -e "${GREEN}Selected image: '$image_name:${tags[$(( choice - 1 ))]}'${RESET}"

    echo ""
}

# Prints the first message
echo -e "${CYAN}Proceeding to create the Docker Container for IdentityConsole version $IDENTITYCONSOLE_VERSION at $(date)...${RESET}"

echo ""

# Checks if the Docker Container for IdentityConsole exists
echo -e "${YELLOW}Checking if the Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME' exists...${RESET}"

echo ""

# Checks for the IdentityConsole Docker Container existance
docker container ps -a | grep -q "$IDENTITYCONSOLE_CONTAINER_NAME"
IDC_CONTAINER_EXISTS=$?

# If the Docker Container doesn't exist, it will be created. Otherwise, a message will be printed and the script will exit
if [ $IDC_CONTAINER_EXISTS -ne 0 ]; then
    echo -e "${RED}The Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME' don't exist.${RESET}"
    
    echo ""

    # Step 0: Selects the IdentityConsole Docker Image (Original Patch or one of the patches) used to build the container
    select_image_tag "$IDENTITYCONSOLE_IMAGE_NAME" "$IDENTITYCONSOLE_VERSION" IDENTITYCONSOLE_IMAGE_TAG

    # If a patch image was selected, uses the silent.properties file of that patch (pulled into 'patches/<patch folder>') when it exists
    if [[ "$IDENTITYCONSOLE_IMAGE_TAG" != "$IDENTITYCONSOLE_VERSION" ]]; then
        for PATCH_DIR in "$(dirname "$HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE")"/patches/*/; do
            PATCH_FOLDER=$(basename "$PATCH_DIR")
            PATCH_TAG="${PATCH_FOLDER% Patch}"
            PATCH_TAG=$(echo "${PATCH_TAG// /_}" | tr -cd 'A-Za-z0-9_.-')

            if [[ "$PATCH_TAG" == "$IDENTITYCONSOLE_IMAGE_TAG" && -f "${PATCH_DIR}silent.properties" ]]; then
                HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE="${PATCH_DIR}silent.properties"
            fi
        done
    fi

    echo -e "${CYAN}Using the silent.properties file '$HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE'.${RESET}"

    echo ""

    # Step 1: Adding a route to the IdentityConsole Docker Container
    echo -e "${YELLOW}Adding a route to the Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME' to the '$HOST_CUSTOM_NETWORK_INTERFACE'...${RESET}"

    echo ""

    nmcli connection modify ${HOST_CUSTOM_NETWORK_INTERFACE} +ipv4.routes "${IDENTITYCONSOLE_CONTAINER_IPADDRESS}/32"

    # Brings the network interface up to apply the new route
    nmcli connection up ${HOST_CUSTOM_NETWORK_INTERFACE}
    
    echo ""

    # Step 2: Waits until the EDirectory LDAPS port answers with its certificate
    # IdentityConsole auto-fetches the EDirectory CA certificate on its first start. If EDirectory is not ready yet,
    # the first configuration fails and the container keeps restarting with "keys.pfx password not stored"
    EDIRECTORY_LDAPS_ENDPOINT=$(grep -E '^EDIR_HOST=' "$HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE" | head -n 1 | cut -d '=' -f2- | tr -d '"' | awk '{print $1}')

    # Checks if the EDirectory LDAPS endpoint was found in the silent.properties file
    if [[ -z "$EDIRECTORY_LDAPS_ENDPOINT" ]]; then
        echo -e "${RED}Error: EDIR_HOST not found in '$HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE'.${RESET}"

        exit 1
    fi

    echo -e "${YELLOW}Waiting for EDirectory LDAPS '$EDIRECTORY_LDAPS_ENDPOINT' to be ready (timeout: ${EDIRECTORY_LDAPS_WAIT_TIMEOUT:-600}s)${RESET}"

    echo ""

    EDIRECTORY_LDAPS_WAITED=0

    until timeout 10 openssl s_client -connect "$EDIRECTORY_LDAPS_ENDPOINT" </dev/null 2>/dev/null | grep -q "BEGIN CERTIFICATE"; do
        if (( EDIRECTORY_LDAPS_WAITED >= ${EDIRECTORY_LDAPS_WAIT_TIMEOUT:-600} )); then
            echo ""

            echo -e "${RED}Error: EDirectory LDAPS '$EDIRECTORY_LDAPS_ENDPOINT' was not ready after ${EDIRECTORY_LDAPS_WAIT_TIMEOUT:-600} seconds.${RESET}"

            exit 1
        fi

        printf '.'
        sleep 5
        EDIRECTORY_LDAPS_WAITED=$(( EDIRECTORY_LDAPS_WAITED + 5 ))
    done

    echo ""

    # Gives EDirectory some extra seconds to finish its start after LDAPS answers
    sleep 15

    echo -e "${GREEN}EDirectory LDAPS '$EDIRECTORY_LDAPS_ENDPOINT' is ready.${RESET}"

    echo ""

    # Step 3: Builds the IdentityConsole Docker Container
    echo -e "${YELLOW}Building the Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME'...${RESET}"

    echo ""

    docker run -d --name $IDENTITYCONSOLE_CONTAINER_NAME --restart unless-stopped --hostname $IDENTITYCONSOLE_CONTAINER_HOSTNAME --network $DOCKER_NETWORK_NAME --ip $IDENTITYCONSOLE_CONTAINER_IPADDRESS -p $IDENTITYCONSOLE_HTTPS_PORT:$IDENTITYCONSOLE_HTTPS_PORT -v "$HOST_IDENTITYCONSOLE_SILENT_PROPERTIES_FILE:$IDENTITYCONSOLE_SILENT_PROPERTIES_FILE:ro" -v $HOST_EDIRECTORY_DEFAULT_PEM_FILE:$IDENTITYCONSOLE_EDIRECTORY_ETC_DEFAULT_PEM_FILE:ro -v $HOST_EDIRECTORY_DEFAULT_PEM_FILE:$IDENTITYCONSOLE_EDIRECTORY_CERT_DEFAULT_PEM_FILE:ro $IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_IMAGE_TAG
    build_idc_container_status=$?                                                                         # Captures the exit code immediately
    check_success $build_idc_container_status "Failed to build the '$IDENTITYCONSOLE_CONTAINER_NAME' Docker Container."

    echo ""

    # Copies the keys.pfx file from the EDirectory Docker Container to the Host Machine
    echo -e "${YELLOW}Waiting for the keys.pfx certificate file creation${RESET}"

    echo ""

    until docker exec $IDENTITYCONSOLE_CONTAINER_NAME test -f "$IDENTITYCONSOLE_EDIRECTORY_DEFAULT_PFX_FILE"; do
        printf '.'
	sleep 2
    done

    echo ""

    echo ""

    echo -e "${GREEN}'$IDENTITYCONSOLE_EDIRECTORY_DEFAULT_PFX_FILE' is now available.${RESET}"

    echo ""
    
    echo -e "${YELLOW}Copying the Default PFX file from the IdentityConsole Docker Container to the host machine...${RESET}"
    
    echo ""

    # Copies the Default PFX file from the IdentityConsole Docker Container to the Host Machine 
    # both to the Certificates Directory and to the eDirectory API Required Files Directory
    docker cp $IDENTITYCONSOLE_CONTAINER_NAME:$IDENTITYCONSOLE_EDIRECTORY_DEFAULT_PFX_FILE $HOST_IDENTITYCONSOLE_CERTIFICATES_DIRECTORY
    docker cp $IDENTITYCONSOLE_CONTAINER_NAME:$IDENTITYCONSOLE_EDIRECTORY_DEFAULT_PFX_FILE $HOST_EDIRECTORY_API_REQUIRED_FILES_DIRECTORY

    echo ""

    # Shows the Certificates Directory content to confirm that the Default PFX file was copied successfully
    echo -e "${CYAN}Showing IdentityConsole Docker Container Certificates Directory:${RESET}"
    ls -l $HOST_IDENTITYCONSOLE_CERTIFICATES_DIRECTORY

    echo ""

    # Shows the new Docker Container information
    echo -e "${CYAN}New Docker Container created:${RESET}"
    docker ps -a --filter "name=$IDENTITYCONSOLE_CONTAINER_NAME"

    echo ""
       
    echo -e "${GREEN}The Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME' was created successfully from the image '$IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_IMAGE_TAG'.${RESET}"

    echo ""
else
   echo -e "${YELLOW}The Docker Container '$IDENTITYCONSOLE_CONTAINER_NAME' already exist.${RESET}"

   exit 0
fi

# Prints the final message
echo -e "${GREEN}Execution completed successfully!${RESET}"