# ansible

Fully automated development environment inspired from https://github.com/TechDufus/dotfiles

## Goals

Provide fully automated multiple-OS development environment that is easy to set up and maintain.

### Why Ansible?

Ansible replicates what we would do to set up a development environment pretty well. There are many automation solutions out there - I happen to enjoy using Ansible.

## Requirements

The project requires `community.general` 13.5.0. Install the pinned
dependencies with `ansible-galaxy install -r requirements.yml`; Ansible's
default collection paths work across Python versions.

### Operating System

This Ansible playbook only supports multiple OS's on a per-role basis. This gives a high level of flexibility to each role.

This means that you can run a role, and it will only run if your current OS is configured for that role.

This is accomplished with this `template` `main.yml` task in each role:

```yaml
---
- name: "{{ role_name }} | Checking for Distribution Config: {{ ansible_facts.distribution }}"
  ansible.builtin.stat:
    path: "{{ role_path }}/tasks/os/{{ ansible_facts.distribution }}.yml"
  register: distribution_config

- name: "{{ role_name }} | Run Tasks: {{ ansible_facts.distribution }}"
  ansible.builtin.include_tasks: "{{ role_path }}/tasks/os/{{ ansible_facts.distribution }}.yml"
  when: distribution_config.stat.exists
```

The first task checks for the existence of a `roles/<target role>/tasks/os/<current_distro>.yml` file. If that file exists (example `current_distro:MacOSX` and a `MacOSX.yml` file exists) it will be run automatically. This keeps roles from breaking if you run a role that isn't yet supported or configured for the system you are running `dotfiles` on.

When Ubuntu and Rocky share role tasks, their distribution files include tasks
from the role's `tasks/os/common.yml` or `tasks/os/common/` directory.

Currently configured 'bootstrap-able' OS's:

- Ubuntu
- Rocky Linux 9 (GNOME desktop)
- Archlinux (btw)
- MacOSX (darwin)

`bootstrap-able` means the pre-dotfiles setup is configured and performed automatically by this project. For example, before we can run this ansible project, we must first install ansible on each OS type.

To see details, see the `__task "Loading Setup for detected OS: $ID"` section of the `bin/dotfiles` script to see how each OS type is being handled.

### System Upgrade

Verify your `supported OS` installation has all latest packages installed before running the playbook.

```
# Ubuntu
sudo apt-get update && sudo apt-get upgrade -y
# Rocky Linux 9
sudo dnf upgrade -y
# Arch
sudo pacman -Syu
# MacOSX (brew)
brew update && brew upgrade
```

> [!NOTE]
> This may take some time...

## Setup

### all.yml values file

The `all.yml` file allows you to personalize your setup to your needs. This file will be created in the file located at `~/.dotfiles/group_vars/all.yaml` after you [Install this dotfiles](#install) and include your desired settings.

Below is a list of all available values. Not all are required but incorrect values will break the playbook if not properly set.

| Name          | Type                              | Required |
| ------------- | --------------------------------- | -------- |
| default_roles | list `(for roles to run)`         | yes      |
| env           | object `(see ENV Variable below)` | yes      |
| op            | object `(see OP Variable below)`  | yes      |
| system_host   | map of IP addresses to hostnames  | no       |

On non-WSL systems, `system_host` entries are managed in a block in `/etc/hosts`;
existing entries outside that block are preserved. For example:

```yaml
system_host:
  "192.0.2.10": "example.internal"
```

Removing an entry from `system_host` removes it from the managed block. Entries
already present outside the block are not changed.

On Ubuntu and Rocky Linux, the fonts role downloads missing Meslo font files and refreshes the
font cache when a file changes. Existing font files are not updated automatically.
The default location is `~/.fonts`; select `MesloLGS NF` in the terminal's font
settings. If the terminal runs on another machine, install the font there too.

To configure the default GNOME Terminal profile on Ubuntu or Rocky Linux, enable
`fonts_configure_gnome_terminal` (default `false`) in `group_vars/all.yml` or
run `dotfiles -t fonts -e '{"fonts_configure_gnome_terminal":true}'`. Run it as
the desktop user from a graphical session with GNOME Terminal, `gsettings`,
Python GObject, and the Pango introspection bindings installed. The role keeps
the current effective font size and does not change other profiles. On Ubuntu,
the Python GObject package is `python3-gi`.

On Rocky Linux 9, install `python3-gobject`, `pango`, and `gnome-terminal` for
the optional terminal profile configuration. The bootstrap enables EPEL and CRB
and installs Ansible Core 2.21.5 in `~/.local/share/dotfiles/ansible` using
Python 3.12. Rocky system packages are upgraded on each system-role run;
Homebrew supplies `eza` and the existing development tools.

For a new Linux Homebrew installation, the Linuxbrew role creates the default
prefix for the invoking user using Ansible privilege escalation. An existing
prefix must already be writable by that user; its ownership is not changed.

### Neovim plugins

The Neovim configuration requires Neovim 0.12 or newer and Tree-sitter CLI
0.26.1 or newer. The Neovim role installs the CLI alongside Neovim. Treesitter
parsers install asynchronously on first use; installation errors are reported
in Neovim and details are available with `:TSLog`.

The Neovim role replaces the deployed `lazy-lock.json` with the repository's
lockfile. Missing plugins installed at startup use its locked revisions; already
installed plugins are not changed automatically. The initial `lazy.nvim`
bootstrap uses its `stable` branch. Lazy.nvim can rewrite the lockfile after
installing missing plugins, recording existing revisions instead of the baseline.
To restore the baseline, let installations finish, close Neovim, rerun the role,
reopen Neovim, and run `:Lazy restore`. This also restores `lazy.nvim` itself.
After migrating from the older Treesitter configuration, run `:TSUpdate` and
restart Neovim to update existing parsers as well. If `:Lazy restore` replaced
the Treesitter plugin, restart Neovim before running `:TSUpdate`.

Run the focused configuration checks from the repository root with
`nvim --headless -u NONE -l roles/neovim/tests/treesitter.lua`.

To update the baseline, run `:Lazy update`, test the configuration, and copy
`~/.config/nvim/lazy-lock.json` (or its location under `XDG_CONFIG_HOME`) to
`roles/neovim/files/lazy-lock.json` before running the role again. The lockfile
does not pin separately installed tools. The Treesitter plugin specifies parser
revisions; the tmux parser revision is configured separately.

### 1Password Integration

This project depends on a 1Password vault. This means you must have a setup and authenticated `op-cli` for CLI access to your vault. This can be done by installing the 1Password desktop application **OR** can be setup with the `op` cli only, but it a bit more annoying that way since the CLI tool can directly integrate with the Desktop application.

The initial run of `dotfiles` on a new system **should** error without 1Password being setup and having access to a vault (currently defaults to `my.1password.com`)

On Rocky Linux 9, the bootstrap installs the 1Password RPM and CLI. Sign in to
the desktop app and enable its CLI integration before rerunning the script.
The Rocky SSH key item is `op://Dev Environment/Rocky-9 SSH Key` and must have
`text` (the key filename), `private key`, and `public key` fields.

#### ENV Variable

Manage environment variables in order to avoid having to do lookup(..., ...) calls throughout the code

##### env.xdg_config_dir

`env.xdg_config_dir` follows `XDG_CONFIG_HOME`, defaulting to `~/.config`
when it is unset.

NVM and the Node role use `env.xdg_config_dir/nvm`, defaulting to
`~/.config/nvm`. Existing `~/.nvm` installations are not migrated. The
`dotfiles` wrapper currently sets `XDG_CONFIG_HOME` to `~/.config`. Existing
unmanaged NVM initialization in `.zshrc` is left unchanged and may need updating.

#### OP (1Password) Variable

Manage environment-critical items without needing `ansible-vault`, by using your `1Password` vault.

> [!NOTE]
> Currently, unless an `account` value is specified, the following `op` vaults assume `my.1password.com` vault.

##### op.git

`op.git` is where you will store any git-related vault paths. All values must be paths to vault.

###### op.git.personal

This variable stores `username` and `email` for personal github accounts

Example `op.git.personal` config:

```yaml
op:
  git:
    personal:
      username: "op://Dev Environment/Personal Git/username"
      email: "op://Dev Environment/Personal Git/email"
```

###### op.git.work

This variable stores `username` and `email` for work git accounts

Example `op.git.work` config:

```yaml
op:
  git:
    work:
      username: "op://Dev Environment/Work Git/username"
      email: "op://Dev Environment/Work Git/email"
```

## Usage

### Install

This playbook includes a custom shell script located at `bin/dotfiles`. This script is added to your $PATH after installation and can be run multiple times while making sure any Ansible dependencies are installed and updated.

This shell script is also used to initialize your environment after bootstrapping your `supported-OS` and performing a full system upgrade as mentioned above.

> [!NOTE]
> You must follow required steps before running this command or things may become unusable until fixed.

```bash
wget -O - -o /dev/null https://raw.githubusercontent.com/derekloveday/ansible/refs/heads/main/bin/dotfiles | bash
```
OR 
```bash
curl -fsSL https://raw.githubusercontent.com/derekloveday/ansible/main/bin/dotfiles | bash
```

If you want to run only a specific role, you can specify the following bash command:

```bash
wget -O - -o /dev/null https://raw.githubusercontent.com/derekloveday/ansible/refs/heads/main/bin/dotfiles | bash  -s -- --tags comma,seperated,tags
```
OR
```bash
curl -fsSL https://raw.githubusercontent.com/derekloveday/ansible/main/bin/dotfiles | bash -s -- --tags comma,seperated,tags
```

### Update

This repository is continuously updated with new features and settings which become available to you when updating.

To update your environment run the `dotfiles` command in your shell:

```bash
dotfiles
```

This will handle the following tasks:

- Verify Ansible is up-to-date
- Clone this repository locally to `~/.dotfiles`
- Install required `ansible-galaxy` collections and roles
- Run this playbook with the values in `~/.config/dotfiles/group_vars/all.yaml`

This `dotfiles` command is available to you after the first use of this repo, as it adds this repo's `bin` directory to your path, allowing you to call `dotfiles` from anywhere.

Any flags or arguments you pass to the `dotfiles` command are passed as-is to the `ansible-playbook` command.

To exclude roles, pass a list of role names. Exclusions also apply when using tags:

```bash
dotfiles -e '{"exclude_roles":["fonts","tmux"]}'
```

For Example: Running the tmux tag with verbosity

```bash
dotfiles -t tmux -vvv
```

As an added bonus, the tags have tab completion!

```bash
dotfiles -t <tab><tab>
dotfiles -t t<tab>
dotfiles -t ne<tab>
```
