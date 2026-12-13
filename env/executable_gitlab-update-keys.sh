#!/bin/sh

# Update gitlab ssh keys but only if they are not already present
gitlab_update_keys() {
  if ! command -v glab >/dev/null 2>&1; then
    echo "glab command not found, skipping gitlab-keys-update" >&2
    return 1
  fi

  # Self generated ssh key only for Gitlab
  keyFile="${HOME}/.ssh/gitlab"
  keyTitle="gitlab-sauterm"

  # Remove the self generated ssh key if older than 30 days
  if find ${keyFile} -mtime +30 | grep -q .; then
    mv ${keyFile} ${keyFile}.bck
    mv ${keyFile}.pub ${keyFile}.pub.bck
  fi

  # Generate and add the self generated ssh key if not available
  if ! test -f ${keyFile}; then
    # Cleanup the old key if existing
    keyID=$(glab ssh-key list --show-id | grep -e "${keyTitle}" | awk '{print $1}') | xargs 
    test -n "${keyID}" && glab ssh-key delete ${keyID}
    # Generate a key pair and add the public key to Gitlab
    ssh-keygen -t rsa -b 4096 -C "${keyTitle}" -N "" -f ${keyFile}
    cp ${keyFile} ${HOME}/nashome/.ssh
    glab ssh-key add ${keyFile}.pub -t "${keyTitle}" --usage-type "auth"  
  fi

  # YubiKey 
  ssh-add -L | grep -i "Schlüssel für PIV-Authentifizierung" | while read line; do
    if ! glab ssh-key list | grep -e "yubikey" | grep -q "${line:0:80}"; then
      glab ssh-key list --show-id | grep -e "yubikey" | awk '{print $1}' | xargs glab ssh-key delete
      echo $line | glab ssh-key add -t yubikey
    fi
  done
}

{
  gitlab_update_keys > ${HOME}/.ssh/gitlab_update_keys.log 2>&1 || echo "Failed to update Gitlab SSH keys, see ${HOME}/.ssh/gitlab_update_keys.log for details" >&2
} &
