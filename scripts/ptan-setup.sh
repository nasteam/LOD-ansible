#!/bin/sh
# Run this on RHEL1 inside Early Adopter Unified ONTAP 9.20.1 (LOD node 1791).
# That image has no Ansible VM. Do not run it on the jumphost.
#
# ansible-playbook on this image is Python 3.12. The pip on PATH is Python 3.6.
# Installing requests with bare pip does not fix the playbook.
set -e
if ! command -v ansible-playbook >/dev/null 2>&1; then
  if command -v dnf >/dev/null 2>&1; then
    dnf install -y ansible-core
  else
    yum install -y ansible
  fi
fi

SHEBANG=$(head -1 "$(command -v ansible-playbook)")
PY=${SHEBANG#\#\!}
case "$PY" in
  *python*) ;;
  *) PY=/usr/bin/python3.12 ;;
esac
if [ ! -x "$PY" ]; then
  echo "Ansible interpreter not executable: $PY" >&2
  exit 1
fi
echo "Ansible interpreter: $PY"

if ! "$PY" -m pip --version >/dev/null 2>&1; then
  curl -fsSL https://bootstrap.pypa.io/get-pip.py | "$PY"
fi
"$PY" -m pip install requests netapp-ontap
"$PY" -c 'import requests; print("requests", requests.__file__)'

ansible-galaxy collection install netapp.ontap
curl -fsSL -o /tmp/ptan01.yml \
  https://raw.githubusercontent.com/nasteam/LOD-ansible/main/new-playbooks/ptan01.yml
ansible-playbook /tmp/ptan01.yml -e "ansible_python_interpreter=$PY"
