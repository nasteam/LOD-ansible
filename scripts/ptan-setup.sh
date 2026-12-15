#!/bin/sh
# Run this on RHEL1 inside Early Adopter Unified ONTAP 9.20.1 (LOD node 1791).
# That image has no Ansible VM. Do not run it on the jumphost.
#
# ansible-playbook on this image is Python 3.12. The pip on PATH is Python 3.6.
#
#   ./ptan-setup.sh        baseline volume /ptan
#   ./ptan-setup.sh m04    read-only access check
#   ./ptan-setup.sh m05    create /m5data
#   ./ptan-setup.sh m05 verify
#   ./ptan-setup.sh m05 cleanup
#   ./ptan-setup.sh m06    create /m6cache
#   ./ptan-setup.sh m19    TLS readiness, read-only
set -e
MOD=${1:-ptan01}
ACTION=${2:-}
case "$MOD" in
  ptan01|m04|m05|m06|m19) ;;
  *) echo "Use: ptan01, m04, m05, m06, m19" >&2; exit 1 ;;
esac

if ! command -v ansible-playbook >/dev/null 2>&1; then
  if command -v dnf >/dev/null 2>&1; then
    dnf install -y ansible-core
  else
    yum install -y ansible
  fi
fi

SHEBANG=$(head -1 "$(command -v ansible-playbook)")
PY=$(printf '%s\n' "$SHEBANG" | sed 's/^#!//')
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
if [ "$MOD" = ptan01 ]; then
  PLAY=ptan01.yml
else
  PLAY=ptan-$MOD.yml
fi
curl -fsSL -o "/tmp/$PLAY" \
  "https://raw.githubusercontent.com/nasteam/LOD-ansible/main/new-playbooks/$PLAY"

TAGS=""
if [ "$MOD" = m05 ]; then
  TAGS="--tags ${ACTION:-setup}"
fi
if [ "$MOD" = m19 ]; then
  TAGS="--tags readiness"
fi
# shellcheck disable=SC2086
ansible-playbook "/tmp/$PLAY" -e "ansible_python_interpreter=$PY" $TAGS
