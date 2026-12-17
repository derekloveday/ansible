#!/bin/bash
set -euo pipefail

if [[ "${1:-}" != "--container" ]]; then
  repo=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
  exec docker run --rm --volume "$repo:/repo:ro" rockylinux:9 \
    bash /repo/tests/rocky-bootstrap.sh --container
fi

export HOME=/tmp/bootstrap-home USER=testuser HOSTNAME=testhost
export PATH=/tmp/bootstrap-bin:$PATH
mkdir -p "$HOME/.dotfiles" "$HOME/.local/share/dotfiles/ansible/bin" /tmp/bootstrap-bin
cat > /tmp/bootstrap-stub <<'EOF'
#!/bin/bash
printf '%s' "$(basename "$0")" >> "$HOME/calls"
printf ' <%s>' "$@" >> "$HOME/calls"
printf '\n' >> "$HOME/calls"
case "$(basename "$0")" in
  rpm) exit 1 ;;
  python)
    if [[ "$1" == -c ]]; then exit 1; fi
    ;;
  sudo)
    if [[ "$1" == tee ]]; then
      cat > "$HOME/1password.repo"
    fi
    ;;
  ps) echo '1password' ;;
  git) echo ' M placeholder' ;;
  op)
    case "$1" in
      --version) echo '2.0.0' ;;
      read)
        case "$2" in
          */text) printf '%s\n' "${TEST_KEY_NAME:-id_test}" ;;
          */private*) echo 'fake-private-key' ;;
          */public*) echo 'fake-public-key' ;;
          *) exit 1 ;;
        esac
        ;;
    esac
    ;;
esac
EOF
chmod +x /tmp/bootstrap-stub
for command in sudo rpm ps git op; do
  ln -s /tmp/bootstrap-stub "/tmp/bootstrap-bin/$command"
done
for command in python ansible-galaxy ansible-playbook; do
  ln -s /tmp/bootstrap-stub "$HOME/.local/share/dotfiles/ansible/bin/$command"
done

bash /repo/bin/dotfiles --tags fonts
grep -F 'sudo <dnf> <install> <-y> <dnf-plugins-core> <epel-release> <python3.12> <python3.12-pip>' "$HOME/calls"
grep -F 'sudo <dnf> <config-manager> <--set-enabled> <crb>' "$HOME/calls"
grep -F 'python <-m> <pip> <install> <ansible-core==2.21.5>' "$HOME/calls"
grep -F 'op <read> <op://Dev Environment/Rocky-9 SSH Key/text>' "$HOME/calls"
grep -F 'op <read> <op://Dev Environment/Rocky-9 SSH Key/private key>' "$HOME/calls"
grep -F 'op <read> <op://Dev Environment/Rocky-9 SSH Key/public key>' "$HOME/calls"
grep -Fx 'gpgcheck=1' "$HOME/1password.repo"
grep -Fx 'repo_gpgcheck=1' "$HOME/1password.repo"
grep -F 'ansible-playbook <' "$HOME/calls"
test "$(stat -c %a "$HOME/.ssh/id_test")" = 600

export TEST_KEY_NAME=../invalid
if bash /repo/bin/dotfiles > "$HOME/invalid.log" 2>&1; then
  echo 'Unsafe key filename was accepted' >&2
  exit 1
fi
grep -F 'Unable to read a valid SSH key filename' "$HOME/invalid.log"
