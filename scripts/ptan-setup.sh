#!/bin/sh
# Run this on RHEL1 inside Early Adopter Unified ONTAP 9.20.1 (LOD node 1791).
# That image has no Ansible VM. Do not run it on the jumphost.
set -e
if ! command -v ansible-playbook >/dev/null 2>&1; then
  if command -v dnf >/dev/null 2>&1; then
    dnf install -y ansible-core
  else
    yum install -y ansible
  fi
fi
ansible-galaxy collection install netapp.ontap
curl -fsSL -o /tmp/ptan01.yml \
  https://raw.githubusercontent.com/nasteam/LOD-ansible/main/new-playbooks/ptan01.yml
ansible-playbook /tmp/ptan01.yml
