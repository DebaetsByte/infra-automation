#! /bin/bash
#
# Provisioning script for Ansible control node

#--------- Bash settings ------------------------------------------------------

# Enable "Bash strict mode"
set -o errexit   # abort on nonzero exitstatus
set -o nounset   # abort on unbound variable
set -o pipefail  # don't mask errors in piped commands

#--------- Variables ----------------------------------------------------------

# Location of provisioning scripts and files
export readonly PROVISIONING_SCRIPTS="/vagrant/scripts/"
# Location of files to be copied to this server
export readonly PROVISIONING_FILES="${PROVISIONING_SCRIPTS}/${HOSTNAME}"

#---------- Load utility functions --------------------------------------------
#list of VM names and their IP addresses
readonly SSH_DIR="/home/vagrant/.ssh"
readonly KEY_DIR="${SSH_DIR}/keys"
declare -A VM_IPS=(
  ["control"]="172.16.128.253"
  ["srv001"]="172.16.128.1"
  ["srv002"]="172.16.128.2"
  ["srv003"]="172.16.128.3"
  ["srv004"]="172.16.128.4"
  ["srv100"]="172.16.128.100"
  ["r001"]="172.16.255.254"
)
source ${PROVISIONING_SCRIPTS}/util.sh

#---------- Provision host ----------------------------------------------------

log "Starting server specific provisioning tasks on host ${HOSTNAME}"

log "Installing Ansible and dependencies"

dnf install --assumeyes \
  epel-release

dnf install --assumeyes \
  bash-completion \
  bats \
  bind-utils \
  mc \
  psmisc \
  python3-libselinux \
  python3-libsemanage \
  python3-netaddr \
  python3-pip \
  python3-PyMySQL \
  sshpass \
  tree \
  vim-enhanced

if [ ! -d "${KEY_DIR}" ]; then
  log "Creating directory for SSH keys"
  mkdir --parents "${KEY_DIR}"
  chmod 700 "${KEY_DIR}"
fi

chown -R vagrant:vagrant ${SSH_DIR}
chmod 700 "${SSH_DIR}"

for vm_name in "${!VM_IPS[@]}"; do
  vm_key_path="/vagrant/.vagrant/machines/${vm_name}/virtualbox/private_key"
  if [ -f "${vm_key_path}" ]; then
    log "Copying SSH key for ${vm_name}"
    cp "${vm_key_path}" "${KEY_DIR}/${vm_name}_key"
    chmod 600 "${KEY_DIR}/${vm_name}_key"
    chown -R vagrant:vagrant "${KEY_DIR}/${vm_name}_key"
    log "Added SSH key for ${vm_name}"
  else
    log "No SSH key found for ${vm_name}"
  fi
done

for ip in "${!VM_IPS[@]}"; do
  if ping -c 1 -W 1 "${VM_IPS[$ip]}" &> /dev/null; then
    log "Adding known hosts entry for ${ip}"
    ssh-keyscan -H "${VM_IPS[$ip]}" >> "${SSH_DIR}/known_hosts"
  else
    log "Could not add known hosts entry for ${ip}"
  fi
done

sudo --login --non-interactive --user=vagrant -- \
  pip install ansible

# loop hierboven...
# private key voor ssh kopiëren voor juiste permissies in te stellen
# cp /vagrant/.vagrant/machines/srv100/virtualbox/private_key ${KEY_DIR}/srv100_key
# chmod 600 ${KEY_DIR}/srv100_key

# cp /vagrant/.vagrant/machines/srv001/virtualbox/private_key ${KEY_DIR}/srv001_key
# chmod 600 ${KEY_DIR}/srv001_key

# cp /vagrant/.vagrant/machines/srv002/virtualbox/private_key ${KEY_DIR}/srv002_key
# chmod 600 ${KEY_DIR}/srv002_key

# cp /vagrant/.vagrant/machines/srv003/virtualbox/private_key ${KEY_DIR}/srv003_key
# chmod 600 ${KEY_DIR}/srv003_key

# cp /vagrant/.vagrant/machines/r001/virtualbox/private_key ${KEY_DIR}/r001_key
# chmod 600 ${KEY_DIR}/r001_key

# Rollen installeren
sudo --login --non-interactive --user=vagrant -- \
  ansible-galaxy install -r /vagrant/ansible/requirements.yml

# Ansible uitrollen
# servers
sudo --login --non-interactive --user=vagrant -- \
  ansible-playbook -i /vagrant/ansible/inventory.yml /vagrant/ansible/site.yml

# router
sudo --login --non-interactive --user=vagrant -- \
  ansible-playbook -i /vagrant/ansible/inventory.yml /vagrant/ansible/router-config.yml

# dns settings servers
# sudo --login --non-interactive --user=vagrant -- \
#   ansible-playbook -i /vagrant/ansible/inventory.yml /vagrant/ansible/set-dns.yml