#!/bin/bash

# Script that builds a Docker Container for EDirectory version 9.3.3 with a volume and a network in a linux system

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
echo -e "${CYAN}Proceeding to create the Docker Container for EDirectory version $EDIRECTORY_VERSION at $(date)...${RESET}"

echo ""

# Checks if the Docker Volume and the Docker Container for EDirectory exist
echo -e "${YELLOW}Checking if the Docker Container '$EDIRECTORY_CONTAINER_NAME' and the Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' exist...${RESET}"

echo ""

# Checks for the EDirectory LDAP Data Docker Volume existance
docker volume ls | grep -q "$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME"
EDIR_DATA_VOLUME_EXISTS=$?

# Checks for the EDirectory Docker Container existance
docker container ps -a | grep -q "$EDIRECTORY_CONTAINER_NAME"
EDIR_CONTAINER_EXISTS=$?

# Checks if the Docker Volume and the Docker Container for EDirectory exist and if not, proceeds to create them and perform the necessary configurations
if [ $EDIR_DATA_VOLUME_EXISTS -ne 0 ] || [ $EDIR_CONTAINER_EXISTS -ne 0 ]; then
    echo -e "${RED}The Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' and the Docker Container '$EDIRECTORY_CONTAINER_NAME' don't exist.${RESET}"
    
    echo ""

    # Step 0: Selects the EDirectory Docker Image (Original Patch or one of the patches) used to build the container
    select_image_tag "$EDIRECTORY_IMAGE_NAME" "$EDIRECTORY_VERSION" EDIRECTORY_IMAGE_TAG

    # Step 1: Creates a Key file, a Certificate file based on the Key file, a PEM file based on the Key and Certificate files 
    # from the EDirectory Docker Container and adds the Certificate file from the EDirectory Docker Container to the system's trusted CA store
    echo -e "${YELLOW}Generating the Key file '$EDIRECTORY_PRIVATE_KEY_FILE'...${RESET}"

    echo ""
    
    # Generates the Key file for the EDirectory Docker Container
    cd $HOST_EDIRECTORY_CERTIFICATES_DIRECTORY
    openssl genrsa -aes256 -passout pass:"$EDIRECTORY_CERTIFICATE_PASSWORD" -out "$EDIRECTORY_PRIVATE_KEY_FILE" $EDIRECTORY_CERTIFICATE_KEY_SIZE
       
    echo ""

    echo -e "${YELLOW}Generating the certificate file '$EDIRECTORY_CERTIFICATE_FILE' based on the '$EDIRECTORY_PRIVATE_KEY_FILE' key file...${RESET}"

    echo ""

    # Generates the Certificate file based on the Key file for the EDirectory Docker Container
    openssl req -x509 -new -key "$EDIRECTORY_PRIVATE_KEY_FILE" -passin pass:"$EDIRECTORY_CERTIFICATE_PASSWORD" \
     -sha256 -days "$EDIRECTORY_CERTIFICATE_DAYS_VALID" -out "$EDIRECTORY_CERTIFICATE_FILE" \
     -subj "$EDIRECTORY_CERTIFICATE_SUBJECT" \
     -addext "subjectAltName = $EDIRECTORY_CERTIFICATE_SAN_VALUE"

    echo ""

    echo -e "${CYAN}Certificates files generated:${RESET}"
    ls -l $HOST_EDIRECTORY_CERTIFICATES_DIRECTORY

    echo ""

    echo -e "${YELLOW}Adding the certificate file '$EDIRECTORY_CERTIFICATE_FILE' to the system's trusted CA certificates...${RESET}"

    echo ""

    # Copies the Certificate file to the trusted anchors directory
    cp "$HOST_EDIRECTORY_CERTIFICATES_DIRECTORY/$EDIRECTORY_CERTIFICATE_FILE" "/etc/pki/ca-trust/source/anchors/"
    
    # Updates the CA trust database
    update-ca-trust extract

    echo ""

    echo -e "${GREEN}Certificate '$EDIRECTORY_CERTIFICATE_FILE' file has been added to the system CA trust store successfully!${RESET}"
    
    echo ""

    echo -e "${YELLOW}Copies the certificate file '$EDIRECTORY_CERTIFICATE_FILE' to the Docker Client certificates directory...${RESET}"

    echo ""

    # Copies the Certificate files to the Docker client certificates directory
    mkdir -p $HOST_DOCKER_CLIENT_EDIRECTORY_CERTIFICATES_DIRECTORY
    cp $HOST_EDIRECTORY_CERTIFICATES_DIRECTORY/$EDIRECTORY_CERTIFICATE_FILE $HOST_DOCKER_CLIENT_EDIRECTORY_CERTIFICATES_DIRECTORY/$EDIRECTORY_CERTIFICATE_FILE
    systemctl restart docker

    echo ""

    echo -e "${CYAN}Certificates copied to:${RESET}"
    ls -l $HOST_DOCKER_CLIENT_EDIRECTORY_CERTIFICATES_DIRECTORY     

    echo ""

    # Creates the PEM file based on the Key files and Certificate files for the EDirectory Docker Container
    echo -e "${YELLOW}Creating the PEM file '$EDIRECTORY_PEM_FILE' based on the '$EDIRECTORY_PRIVATE_KEY_FILE' key file and '$EDIRECTORY_CERTIFICATE_FILE' certificate file...${RESET}"

    echo "" 

    cat "$EDIRECTORY_PRIVATE_KEY_FILE" "$EDIRECTORY_CERTIFICATE_FILE" > "$EDIRECTORY_PEM_FILE"
    
    echo ""

    echo -e "${CYAN}New files created:${RESET}"
    ls -l     

    echo ""

    # Step 2: Creates the Docker Volume to store the ldap data of the EDirectory Docker Container
    echo -e "${YELLOW}Creating the Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME'...${RESET}"

    echo ""
   
    docker volume create $EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME
    volume_ldap_data_creation_status=$?                                                                        # Captures the exit code immediately
    check_success $volume_ldap_data_creation_status "Failed to create the '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' Docker Volume." 

    echo ""
    
    # Lists the settings of the new Docker Volume 
    echo -e "${CYAN}Showing the summary of the Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' ${RESET}"
    docker volume ls | grep "$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME"

    echo ""

    # Inspects the new Docker Volume
    echo -e "${CYAN}The New Docker Volume settings are the following: ${RESET}"
    docker volume inspect $EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME

    echo ""
    
    echo -e "${GREEN}Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' was created successfully.${RESET}"

    echo ""

    # Step 3: Adding a route to the EDirectory Docker Container
    echo -e "${YELLOW}Adding a route to the Docker Container '$EDIRECTORY_CONTAINER_NAME' to the '$HOST_CUSTOM_NETWORK_INTERFACE'...${RESET}"

    echo ""

    nmcli connection modify ${HOST_CUSTOM_NETWORK_INTERFACE} +ipv4.routes "${EDIRECTORY_CONTAINER_IPADDRESS}/32"

    # Applies the changes
    nmcli connection up ${HOST_CUSTOM_NETWORK_INTERFACE}
    
    echo ""

    # Step 4: Builds the EDirectory Docker Container and attachs it to the recently created Docker Volumes
    echo -e "${YELLOW}Building the Docker Container '$EDIRECTORY_CONTAINER_NAME' and attaching it to the Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME'...${RESET}"

    echo ""

    docker run -d --name $EDIRECTORY_CONTAINER_NAME -p $EDIRECTORY_INSECURE_LDAP_PORT:$EDIRECTORY_INSECURE_LDAP_PORT -p $EDIRECTORY_SECURE_LDAP_PORT:$EDIRECTORY_SECURE_LDAP_PORT -p $EDIRECTORY_NCP_PORT:$EDIRECTORY_NCP_PORT -p $EDIRECTORY_HTTP_PORT:$EDIRECTORY_HTTP_PORT -p $EDIRECTORY_HTTPS_PORT:$EDIRECTORY_HTTPS_PORT --user root --restart unless-stopped --hostname $EDIRECTORY_CONTAINER_HOSTNAME --network $DOCKER_NETWORK_NAME --ip $EDIRECTORY_CONTAINER_IPADDRESS -v $EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME:$EDIRECTORY_DATA_DIRECTORY -v $HOST_EDIRECTORY_CERTIFICATES_DIRECTORY:$EDIRECTORY_CERTIFICATES_DIRECTORY -e NDS_INSTANCE_LIST=$EDIRECTORY_DATA_DIRECTORY/inst/data $EDIRECTORY_IMAGE_NAME:$EDIRECTORY_IMAGE_TAG new -t $EDIRECTORY_TREE_NAME -n o=$EDIRECTORY_ORGANIZATION_NAME -S $EDIRECTORY_SERVER_NAME -a cn=$EDIRECTORY_COMMON_NAME.o=$EDIRECTORY_ORGANIZATION_NAME -w "$EDIRECTORY_ADMIN_PASSWORD" -B $ALL_INTERFACES_PORT@$EDIRECTORY_NCP_PORT -L $EDIRECTORY_INSECURE_LDAP_PORT -l $EDIRECTORY_SECURE_LDAP_PORT    
    build_edir_container_status=$?                                                                         # Captures the exit code immediately
    check_success $build_edir_container_status "Failed to build the '$EDIRECTORY_CONTAINER_NAME' Docker Container."

    echo ""

    # Copies the SSCert.pem file from the EDirectory Docker Container to the Host Machine
    echo -e "${YELLOW}Waiting for the SSCert.pem certificate file creation${RESET}"

    echo ""

    until docker exec $EDIRECTORY_CONTAINER_NAME test -f "$EDIRECTORY_DEFAULT_CERTIFICATE_FILE_DIRECTORY/$EDIRECTORY_DEFAULT_PEM_FILE"; do
        printf '.'
	sleep 2
    done

    echo ""

    echo ""

    echo -e "${GREEN}'$EDIRECTORY_DEFAULT_PEM_FILE' is now available.${RESET}"

    echo ""
    
    echo -e "${YELLOW}Copying the Default PEM file from the EDirectory Docker Container to the host machine...${RESET}"
    
    echo ""

    docker cp $EDIRECTORY_CONTAINER_NAME:$EDIRECTORY_DEFAULT_CERTIFICATE_FILE_DIRECTORY/$EDIRECTORY_DEFAULT_PEM_FILE $HOST_EDIRECTORY_CERTIFICATES_DIRECTORY
    docker cp $EDIRECTORY_CONTAINER_NAME:$EDIRECTORY_DEFAULT_CERTIFICATE_FILE_DIRECTORY/$EDIRECTORY_DEFAULT_PEM_FILE $HOST_EDIRECTORY_API_REQUIRED_FILES_DIRECTORY

    echo ""

    # Shows the new Docker Container information
    echo -e "${CYAN}New Docker Container created:${RESET}"
    docker ps -a --filter "name=$EDIRECTORY_CONTAINER_NAME"

    echo ""
       
    echo -e "${GREEN}The Docker Container '$EDIRECTORY_CONTAINER_NAME' was created successfully from the image '$EDIRECTORY_IMAGE_NAME:$EDIRECTORY_IMAGE_TAG'.${RESET}"

    echo ""
else
    echo -e "${YELLOW}The Docker Volume '$EDIRECTORY_LDAP_DATA_DOCKER_VOLUME_NAME' and the Docker Container '$EDIRECTORY_CONTAINER_NAME' already exist.${RESET}"

    exit 0
fi

# Prints the final message
echo -e "${GREEN}Execution completed successfully!${RESET}"
