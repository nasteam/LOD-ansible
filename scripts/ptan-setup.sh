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
# netapp.ontap imports requests with the interpreter Ansible prints
# (this image uses /usr/bin/python3.12). The RHSM warning is normal here.
if command -v dnf >/dev/null 2>&1; then
  dnf install -y python3-pip python3-requests || true
else
  yum install -y python3-pip python3-requests || true
fi
PY=python3
if [ -x /usr/bin/python3.12 ]; then
  PY=/usr/bin/python3.12
fi
"$PY" -m pip install --upgrade pip || true
"$PY" -m pip install requests netapp-ontap
ansible-galaxy collection install netapp.ontap
curl -fsSL -o /tmp/ptan01.yml \
  https://raw.githubusercontent.com/nasteam/LOD-ansible/main/new-playbooks/ptan01.yml
ansible-playbook /tmp/ptan01.yml
