#!/bin/bash

# Script to pull from OneDrive the installation files for EDirectory version 9.3.1 (25.2) and IdentityConsole 25.2 to deploy Docker Containers
# It also creates the Docker Images for both applications and pushes them to a Private Docker Registry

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
		
# Prints the first message
echo -e "${CYAN}Proceeding to get EDirectory and IdentityConsole installation files from OT-Latam OneDrive on the system at $(date)...${RESET}"

echo ""

# Prompts the user for the EDirectory version
echo -ne "${CYAN}Enter the EDirectory version (e.g: 9.3.1, 9.3.3, etc): ${RESET}"
    
read -r EDIRECTORY_VERSION          # EDirectory version to be installed and backed up

# Checks if the EDirectory version is empty, if it is, prints an error message and exits the script with a non-zero status
if [[ -z "$EDIRECTORY_VERSION" ]]; then
    echo -e "${RED}Error: EDirectory version cannot be empty.${RESET}"

    exit 1
fi

echo ""

#  Prompts the user for the IdentityConsole version
echo -ne "${CYAN}Enter the IdentityConsole version (e.g: 25.2, 26.1, etc): ${RESET}"
    
read -r IDENTITYCONSOLE_VERSION     # IdentityConsole version to be installed and backed up

# Checks if the IdentityConsole version is empty, if it is, prints an error message and exits the script with a non-zero status
if [[ -z "$IDENTITYCONSOLE_VERSION" ]]; then
    echo -e "${RED}Error: IdentityConsole version cannot be empty.${RESET}"
    exit 1
fi

echo ""	              				                                        

# Functions #

# Function that prompts the user to select which OneDrive folder (patch) is pulled for a product
# Parameters: product name, product version, remote OneDrive folder, name of the variable that receives the choice, name of the variable that receives the custom folder name
prompt_patch_folder() {
    local product="$1"
    local version="$2"
    local remote_root="$3"
    local choice_var="$4"
    local name_var="$5"
    local choice=""
    local custom=""

    echo -e "${CYAN}Folders available on OneDrive for ${product} ${version}:${RESET}"
    rclone lsf --dirs-only "$remote_root" | sed 's#/$##; s/^/    - /'

    echo ""

    echo -e "${CYAN}Select which folder to pull for ${product} ${version}:${RESET}"
    echo "  1) Original Patch only (Base installer)"
    echo "  2) All folders (Original Patch + all the patches, every image is loaded)"
    echo "  3) Original Patch + one patch folder (e.g. '${version}.1 Patch')"
    echo -ne "${CYAN}Enter your choice [1-3] (Default: 1): ${RESET}"

    read -r choice

    case "$choice" in
        1)
            echo -e "${GREEN}Selected Option 1: Original Patch only${RESET}"
            ;;
        2)
            echo -e "${GREEN}Selected Option 2: All folders${RESET}"
            ;;
        3)
            echo -ne "${CYAN}Enter the exact folder name inside ${product} ${version} (e.g., '${version}.1 Patch'): ${RESET}"

            read -r custom

            if [[ -z "$custom" ]]; then
                echo -e "${RED}Error: The patch folder name cannot be empty.${RESET}"

                exit 1
            fi

            # Checks that the patch folder exists on OneDrive
            if ! rclone lsf --dirs-only "$remote_root" | grep -qxF "${custom}/"; then
                echo -e "${RED}Error: The folder '${custom}' doesn't exist in '${remote_root}'.${RESET}"

                exit 1
            fi

            echo -e "${GREEN}Selected Option 3: '${custom}'${RESET}"
            ;;
        *)
            echo -e "${YELLOW}Defaulting to Option 1: Original Patch${RESET}"

            choice="1"
            ;;
    esac

    printf -v "$choice_var" '%s' "$choice"
    printf -v "$name_var" '%s' "$custom"

    echo ""
}

# Function that pulls a product folder from OneDrive based on the patch selection
# The Original Patch (or the root folder when the version has no Original Patch folder) is always pulled into the destination directory,
# then the selected patch (option 3) or all the patches (option 2) are pulled into the 'patches/<patch folder>' subdirectories
# Parameters: remote OneDrive folder, local destination directory, patch choice, custom patch folder name
pull_product_folder() {
    local remote_root="$1"
    local dest="$2"
    local choice="$3"
    local custom="$4"
    local base_remote="$remote_root"
    local has_original=false
    local folder=""

    if rclone lsf --dirs-only "$remote_root" | grep -qx "Original Patch/"; then
        has_original=true
        base_remote="$remote_root/Original Patch"
    fi

    rclone copy "$base_remote" "$dest" -P

    if [[ "$choice" == "2" && "$has_original" == true ]]; then
        while IFS= read -r folder; do
            folder="${folder%/}"

            [[ "$folder" == "Original Patch" ]] && continue

            rclone copy "$remote_root/$folder" "$dest/patches/$folder" -P
        done < <(rclone lsf --dirs-only "$remote_root")

    elif [[ "$choice" == "3" ]]; then
        rclone copy "$remote_root/$custom" "$dest/patches/$custom" -P
    fi
}

# Function that tags a loaded Docker Image with the name and tag expected by the next scripts, if they are different
# Parameters: docker load output, expected image (name:tag)
tag_loaded_image() {
    local load_output="$1"
    local expected_image="$2"
    local loaded_image=""

    loaded_image=$(echo "$load_output" | sed -n 's/^Loaded image[^:]*: //p' | tail -n 1)

    if [[ -n "$loaded_image" && "$loaded_image" != "$expected_image" ]]; then
        echo -e "${YELLOW}Tagging '$loaded_image' as '$expected_image'...${RESET}"

        docker tag "$loaded_image" "$expected_image"
    fi
}

# Function that converts a patch folder name into a Docker tag (e.g. '9.3.3.0200 Patch' -> '9.3.3.0200', '26.1.2 Patch' -> '26.1.2')
# Parameters: patch folder name
patch_folder_to_tag() {
    local folder="$1"

    folder="${folder% Patch}"
    folder="${folder// /_}"

    echo "$folder" | tr -cd 'A-Za-z0-9_.-'
}

# Function that loads the Docker Images of all the pulled patches of a product and tags them with the patch name
# The loaded images are added to the PATCH_IMAGES array so they can be pushed to the Private Docker Registry
# Parameters: product directory, image file pattern, image name
load_patch_images() {
    local product_dir="$1"
    local pattern="$2"
    local image_name="$3"
    local patch_dir=""
    local image_file=""
    local patch_tag=""
    local load_output=""

    [[ -d "$product_dir/patches" ]] || return 0

    for patch_dir in "$product_dir"/patches/*/; do
        patch_dir="${patch_dir%/}"
        image_file=$(find "$patch_dir" -maxdepth 1 -type f -name "$pattern" | head -n 1)

        if [[ -z "$image_file" ]]; then
            echo -e "${YELLOW}No image file '$pattern' found in '$patch_dir', skipping it.${RESET}"

            continue
        fi

        patch_tag=$(patch_folder_to_tag "$(basename "$patch_dir")")

        echo -e "${CYAN}Loading the patch image file '$image_file' as '$image_name:$patch_tag'...${RESET}"

        load_output=$(docker load --input "$image_file")
        echo "$load_output"

        tag_loaded_image "$load_output" "$image_name:$patch_tag"

        PATCH_IMAGES+=("$image_name:$patch_tag")

        echo ""
    done
}

PATCH_IMAGES=()     # Docker Images loaded from the patch folders

EDIRECTORY_REMOTE_DIR="ot-latam_onedrive:Back Up/EDirectory/Product Versions/$EDIRECTORY_VERSION/EDirectory_Docker"                  # OneDrive folder of EDirectory version x.x.x
IDENTITYCONSOLE_REMOTE_DIR="ot-latam_onedrive:Back Up/IdentityConsole/Product Versions/$IDENTITYCONSOLE_VERSION/IdentityConsole_Docker"  # OneDrive folder of IdentityConsole version xx.x

# Prompts the user for the EDirectory and IdentityConsole patch folders to pull from OneDrive
prompt_patch_folder "EDirectory" "$EDIRECTORY_VERSION" "$EDIRECTORY_REMOTE_DIR" EDIRECTORY_PATCH_CHOICE EDIRECTORY_PATCH_NAME
prompt_patch_folder "IdentityConsole" "$IDENTITYCONSOLE_VERSION" "$IDENTITYCONSOLE_REMOTE_DIR" IDENTITYCONSOLE_PATCH_CHOICE IDENTITYCONSOLE_PATCH_NAME

# Removes the dots from the versions (9.3.1 -> 931, 25.2 -> 252)
EDIRECTORY_VERSION_FULL="${EDIRECTORY_VERSION//./}"               # EDirectory version number without dots
IDENTITYCONSOLE_VERSION_FULL="${IDENTITYCONSOLE_VERSION//./}"     # IdentityConsole version number without dots	 

# Builds the Back Up and Installation directories for EDirectory and IdentityConsole based on the versions provided by the user
EDIRECTORY_LDAP_BACKUP_DIR="${EDIRECTORY_LDAP_BACKUP_BASE_DIR}/${IDENTITYCONSOLE_VERSION}"                              # Back Up directory where EDirectory version x.x.x, EDirectory API and IdentityConsole version xx.x files will be stored  
EDIRECTORY_API_REQUIRED_FILES_DIRECTORY="${EDIRECTORY_API_BASE_DIRECTORY}/${IDENTITYCONSOLE_VERSION}/required_files"    # Host local directory of the required files to build the EDirectory API Docker Container
EDIRECTORY_LDAP_INSTALLATION_DIR="${EDIRECTORY_LDAP_BACKUP_BASE_DIR}/EDirectory/${EDIRECTORY_VERSION}"                  # Installation directory where EDirectory version x.x.x files will be installed
IDENTITYCONSOLE_LDAP_INSTALLATION_DIR="${EDIRECTORY_LDAP_BACKUP_BASE_DIR}/IdentityConsole/${IDENTITYCONSOLE_VERSION}"   # Installation directory where IdentityConsole version xx.x files will be installed

# Verifies the Back Up directory for EDirectory version x.x.x and IdentityConsole version xx.x existance 
if [[ -d "$EDIRECTORY_LDAP_BACKUP_DIR" ]]; then
    echo -e "${GREEN}Back Up directories for EDirectory $EDIRECTORY_VERSION and IdentityConsole $IDENTITYCONSOLE_VERSION already exist.${RESET}"

    echo ""
    
    exit 0
else
    echo -e "${RED}Back Up directories for EDirectory $EDIRECTORY_VERSION and IdentityConsole $IDENTITYCONSOLE_VERSION version don't exist.${RESET}"

    echo ""

    # Step 1: Logs into the Private Docker Registry
    echo -e "${YELLOW}Logging into the private Docker Registry '$CUSTOM_REGISTRY_URL'...${RESET}"

    echo "$REGISTRY_PASSWORD" | docker login "$CUSTOM_REGISTRY_URL" -u "$REGISTRY_USER" --password-stdin

    echo ""

    # Step 2: Creates the Back Up directory for EDirectory version x.x.x and IdentityConsole version xx.x (where the back up files will be stored)
    echo -e "${YELLOW}Creating the Back Up directory for EDirectory version $EDIRECTORY_VERSION and IdentityConsole version $IDENTITYCONSOLE_VERSION...${RESET}"

    echo ""

    mkdir -p $EDIRECTORY_LDAP_INSTALLATION_DIR                          
    mkdir -p $IDENTITYCONSOLE_LDAP_INSTALLATION_DIR
   
    echo ""

    # Step 3: Pulls EDirectory version x.x.x and IdentityConsole version xx.x installation files into the Linux Server
    echo -e "${YELLOW}Pulling EDirectory version $EDIRECTORY_VERSION installation files from OneDrive to the Back Up directory...${RESET}"
   
    echo ""

    pull_product_folder "$EDIRECTORY_REMOTE_DIR" "$EDIRECTORY_LDAP_BACKUP_DIR/EDirectory/$EDIRECTORY_VERSION" "$EDIRECTORY_PATCH_CHOICE" "$EDIRECTORY_PATCH_NAME"
    pull_product_folder "$IDENTITYCONSOLE_REMOTE_DIR" "$EDIRECTORY_LDAP_BACKUP_DIR/IdentityConsole/$IDENTITYCONSOLE_VERSION" "$IDENTITYCONSOLE_PATCH_CHOICE" "$IDENTITYCONSOLE_PATCH_NAME"
    cd $EDIRECTORY_LDAP_BACKUP_DIR/IdentityConsole/$IDENTITYCONSOLE_VERSION
    cp -f Silent_Properties_Modified/silent.properties silent.properties

    # Prepares the modified silent.properties file of each pulled IdentityConsole patch
    for PATCH_DIR in patches/*/; do
        if [[ -f "${PATCH_DIR}Silent_Properties_Modified/silent.properties" ]]; then
            cp -f "${PATCH_DIR}Silent_Properties_Modified/silent.properties" "${PATCH_DIR}silent.properties"
        fi
    done

    cd $EDIRECTORY_LDAP_BACKUP_DIR/EDirectory/$EDIRECTORY_VERSION
    cp -f eDirAPI_Conf/edirapi.conf $EDIRECTORY_API_REQUIRED_FILES_DIRECTORY

    echo ""

    echo -e "${CYAN}Extracted files on the EDirectory version $EDIRECTORY_VERSION Back Up directory:${RESET}"
    ls -l $EDIRECTORY_LDAP_BACKUP_DIR/EDirectory/$EDIRECTORY_VERSION

    echo ""

    echo -e "${CYAN}Extracted files on the IdentityConsole version $IDENTITYCONSOLE_VERSION Back Up directory:${RESET}"
    ls -l $EDIRECTORY_LDAP_BACKUP_DIR/IdentityConsole/$IDENTITYCONSOLE_VERSION

    echo ""

    # Step 4: Creates the Docker Images for EDirectory x.x.x version and IdentityConsole xx.x version
    echo -e "${YELLOW}Creating the Docker Images for EDirectory version $EDIRECTORY_VERSION and IdentityConsole version $IDENTITYCONSOLE_VERSION...${RESET}"

    echo ""
    
    # Loads the Docker Image for EDirectory version x.x.x
    echo -e "${CYAN}Loading the Docker Image for EDirectory version $EDIRECTORY_VERSION:${RESET}"
    cd $EDIRECTORY_LDAP_BACKUP_DIR/EDirectory/$EDIRECTORY_VERSION

    # Loads the patch images first (tagged with the patch name) and the Original Patch image last,
    # so the version tag always points to the Original Patch image even if a patch image comes with the same tag
    load_patch_images "$EDIRECTORY_LDAP_BACKUP_DIR/EDirectory/$EDIRECTORY_VERSION" "eDirectory_*.tar.gz" "$EDIRECTORY_IMAGE_NAME"

    echo -e "${CYAN}Loading the Original Patch image file 'eDirectory_$EDIRECTORY_VERSION_FULL.tar.gz' as '$EDIRECTORY_IMAGE_NAME:$EDIRECTORY_VERSION'...${RESET}"

    LOAD_OUTPUT=$(docker load --input "eDirectory_$EDIRECTORY_VERSION_FULL.tar.gz")
    echo "$LOAD_OUTPUT"

    tag_loaded_image "$LOAD_OUTPUT" "$EDIRECTORY_IMAGE_NAME:$EDIRECTORY_VERSION"

    echo ""
    
    # Loads the Docker Image for EDirectory API version xx.x
    echo -e "${CYAN}Loading the Docker Image for EDirectory API version $IDENTITYCONSOLE_VERSION:${RESET}"
    docker load --input eDirAPI_$IDENTITYCONSOLE_VERSION_FULL.tar.gz

    echo ""
    
    # Loads the Docker Image for IdentityConsole version xx.x
    echo -e "${CYAN}Loading the Docker Image for IdentityConsole version $IDENTITYCONSOLE_VERSION:${RESET}" 
    cd $EDIRECTORY_LDAP_BACKUP_DIR/IdentityConsole/$IDENTITYCONSOLE_VERSION

    # Loads the patch images first (tagged with the patch name) and the Original Patch image last
    load_patch_images "$EDIRECTORY_LDAP_BACKUP_DIR/IdentityConsole/$IDENTITYCONSOLE_VERSION" "identityconsole.tar.gz" "$IDENTITYCONSOLE_IMAGE_NAME"

    echo -e "${CYAN}Loading the Original Patch image file 'identityconsole.tar.gz' as '$IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_VERSION'...${RESET}"

    LOAD_OUTPUT=$(docker load --input identityconsole.tar.gz)
    echo "$LOAD_OUTPUT"

    tag_loaded_image "$LOAD_OUTPUT" "$IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_VERSION"

    echo ""
    
    # Shows the new Docker Images recently created
    echo -e "${CYAN}New Docker Images created for EDirectory and IdentityConsole:${RESET}"
    docker images | grep -E "($EDIRECTORY_IMAGE_NAME|$EDIRECTORY_API_IMAGE_NAME|$IDENTITYCONSOLE_IMAGE_NAME)"

    echo ""

    # Step 5: Tags and Pushes the Docker Images into the Private Docker Registry
    echo -e "${YELLOW}Checks if the LDAP Docker Images already exist in the Private Docker Registry...${RESET}"

    echo ""

    # Step 6: Checks if the 3 Docker LDAP Images exists in the Private Docker Registry
    if curl -s -k -u "$REGISTRY_USER:$REGISTRY_PASSWORD" "https://${CUSTOM_REGISTRY_URL}/v2/edirectory/tags/list" | grep -q "${EDIRECTORY_VERSION}" && curl -s -k -u "$REGISTRY_USER:$REGISTRY_PASSWORD" "https://${CUSTOM_REGISTRY_URL}/v2/edirectory-api/tags/list" | grep -q "${IDENTITYCONSOLE_VERSION}" && curl -s -k -u "$REGISTRY_USER:$REGISTRY_PASSWORD" "https://${CUSTOM_REGISTRY_URL}/v2/identityconsole/tags/list" | grep -q "${IDENTITYCONSOLE_VERSION}"; then
        # If the 3 Docker Images already exist in the Private Docker Registry, it sets ALL_LDAP_DOCKER_IMAGES_EXIST variable to true
        ALL_LDAP_DOCKER_IMAGES_EXIST=true
    else
        # If one or more of the 3 Docker Images are missing in the Private Docker Registry, it sets ALL_LDAP_DOCKER_IMAGES_EXIST variable to false
        ALL_LDAP_DOCKER_IMAGES_EXIST=false
    fi

    # Checks the value of ALL_LDAP_DOCKER_IMAGES_EXIST variable and proceeds to push the Docker Images to the Private Docker Registry 
    # if one or more of them are missing
    if $ALL_LDAP_DOCKER_IMAGES_EXIST; then
        echo -e "${GREEN}All LDAP Docker Images already exist in the Private Docker Registry.${RESET}"

        echo ""
    
    # If one or more of the LDAP Docker Images are missing in the Private Docker Registry, it tags and pushes the Docker Images to the Private Docker Registry
    else
        # Step 7: Tags and pushes the Docker Images to the Private Docker Registry if one or more of them are missing
        echo -e "${YELLOW}One or more of the LDAP Docker Images are missing in the Private Docker Registry.${RESET}"

        echo ""

        echo -e "${YELLOW}Tagging and pushing Docker Images to the Private Registry...${RESET}"

        echo ""

        # Tags and pushes EDirectory Docker Image
        docker tag $EDIRECTORY_IMAGE_NAME:$EDIRECTORY_VERSION $CUSTOM_REGISTRY_URL/$EDIRECTORY_IMAGE_NAME:$EDIRECTORY_VERSION
        docker push $CUSTOM_REGISTRY_URL/$EDIRECTORY_IMAGE_NAME:$EDIRECTORY_VERSION

        echo ""

        # Tags and pushes EDirectory API Docker Image
        docker tag $EDIRECTORY_API_IMAGE_NAME:$IDENTITYCONSOLE_VERSION $CUSTOM_REGISTRY_URL/$EDIRECTORY_API_IMAGE_NAME:$IDENTITYCONSOLE_VERSION
        docker push $CUSTOM_REGISTRY_URL/$EDIRECTORY_API_IMAGE_NAME:$IDENTITYCONSOLE_VERSION

        echo ""

        # Tags and pushes IdentityConsole Docker Image
        docker tag $IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_VERSION $CUSTOM_REGISTRY_URL/$IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_VERSION
        docker push $CUSTOM_REGISTRY_URL/$IDENTITYCONSOLE_IMAGE_NAME:$IDENTITYCONSOLE_VERSION

        echo ""

        echo -e "${GREEN}EDirectory Application, EDirectory API and Identity Console Docker Images successfully pushed into the Private Registry!${RESET}"

        echo ""

        # Step 9: Shows all the repositories in the Docker Private Registry
        echo -e "${CYAN}Fetching the Docker Registry repository catalog from '$CUSTOM_REGISTRY_URL'...${RESET}"
        curl -s -k -u "$REGISTRY_USER:$REGISTRY_PASSWORD" "https://${CUSTOM_REGISTRY_URL}/v2/_catalog" | jq .

        echo ""
    fi

    # Step 8: Tags and pushes the patch Docker Images to the Private Docker Registry
    if (( ${#PATCH_IMAGES[@]} > 0 )); then
        echo -e "${YELLOW}Tagging and pushing the patch Docker Images to the Private Registry...${RESET}"

        echo ""

        for PATCH_IMAGE in "${PATCH_IMAGES[@]}"; do
            docker tag "$PATCH_IMAGE" "$CUSTOM_REGISTRY_URL/$PATCH_IMAGE"
            docker push "$CUSTOM_REGISTRY_URL/$PATCH_IMAGE"

            echo ""
        done

        echo -e "${GREEN}Patch Docker Images successfully pushed into the Private Registry: ${PATCH_IMAGES[*]}${RESET}"

        echo ""
    fi
fi

# Prints the final message
echo -e "${GREEN}Execution completed successfully!${RESET}"