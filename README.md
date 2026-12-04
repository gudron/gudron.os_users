gudron.os_users
===============

Ansible meta-role for manage operation system users/groups. users, users shells

Supported platforms
-------------------

The role supports the following platforms:

  * Ubuntu 22.04 (jammy), 24.04 (noble) and 26.04 (resolute);
  * Debian 10 (buster), 11 (bullseye), 12 (bookworm) and 13 (trixie).

Support for Ubuntu 20.04 (focal) was dropped as it reached end of
standard support.

Role Variables
--------------

### General variables

  * `users_list: list`
    List of users parameters. Like `name`, `shell`, `password` and etc.

    Supported parameters: [defaults/main.yml](defaults/main.yml).

    This values passed *as is* to `gudron.os_users_manager` role.

    For getting more information about user variables check [gudron.os_users_manager](https://github.com/gudron/gudron.os_users_manager/blob/master/README.md) role documentation.

  * `groups_list: list`
    List of groups parameters.

  Supported parameters: [defaults/main.yml](defaults/main.yml).


Dependencies
------------

  * gudron.os_users_manager - [Role for manage operation system users and groups](https://github.com/gudron/gudron.os_users_manager)
  * gudron.shells - [Roles for install shells](https://github.com/gudron/gudron.shells)
  * gudron.shells_preparer - [Role for preprare user shell environment](https://github.com/gudron/gudron.shells_preparer)
  * gudron.sudo - [Role for install sudo package and manage sudo privelegies](https://github.com/gudron/gudron.sudo)

### Installing dependencies

Dependencies are not installed automatically when this role is
installed, and they are not vendored inside the role: they must be
declared in the consuming playbook requirements file and installed
at the playbook level before the role is used:

```bash
ansible-galaxy role install -r requirements.yml
```

The role repository ships a `requirements.yml` file (in the root of
the repository) with the exact dependency versions this role is
developed and tested against; the following fragment can be added
to the consumer playbook `requirements.yml` file as is:

```yaml
  - name: gudron.os_users_manager
    scm: git
    src: 'https://github.com/gudron/gudron.os_users_manager.git'
    version: '52af6bd0b97374108ba998c15a4033aaf3fcca88'

  - name: gudron.shells
    scm: git
    src: 'https://github.com/gudron/gudron.shells.git'
    version: 'd392cb874aceedd71ca5b19667573d9cc4351d14'

  - name: gudron.shells_preparer
    scm: git
    src: 'https://github.com/gudron/gudron.shells_preparer.git'
    version: '9396381c301d4c386860272aa3ca85c9ced67bf6'

  - name: gudron.sudo
    scm: git
    src: 'https://github.com/gudron/gudron.sudo.git'
    version: '5cc346b3b1f39ba8b0d1e6803a93d42bf70b0819'
```

### Dependencies in the Molecule scenario

The `default` Molecule scenario installs the role dependencies
declared in the repository `requirements.yml` (and the collections
declared in the scenario `collections.yml`) on every run into a
scenario-scoped ephemeral directory: the install is forced, so the
declared versions are always downloaded anew, no stale cached
copies can leak between runs, and neither the workspace nor the
role directory is touched. The scenario resolves this role itself
from the parent directory of the repository checkout, while the
freshly installed dependency copies take precedence over any
same-named roles found elsewhere.

### Installing collections via Makefile

The role repository ships a `Makefile` that automates installation
of the collections declared in `requirements.yml`:

  * `make update_collections` - removes the local `collections/`
    content and installs the collections declared in
    `requirements.yml` into `collections/` (if no `collections:`
    section is declared, the target is a no-op);
  * `make clean_collections` - removes the local `collections/`
    content without installing anything.

The `collections/` directory is excluded from version control via
`.gitignore`.

Instalation
-----------

Add **gudron.os_users** role to your *requirements* file.

```yaml
  - src: git@github.com:gudron/gudron.os_users.git
    scm: git
    version: master
```

Install roles via **ansible-galaxy** tool.

```bash
ansible-galaxy install -p roles -r requirements.yml
```

Example Playbook
----------------

    - hosts: example_project:&example_project_stage
      any_errors_fatal: "{{ any_errors_fatal | default(true) }}"
      gather_facts: True

      roles:
        - name: gudron.os_users
          vars:
            users_list:
              - name: ansible_example
                is_sudo: yes
                no_pwd_sudo: false
                shell: /bin/dash
                password: "{{ vault_example_user_password }}"
                email: example@example.com
                groups:
                  - sudo
                  - example_group2
                ssh:
                  keys:
                    - priv: /path/to/existen/ssh/key/ansible_example.pem
                      pub: /path/to/existen/ssh/key/ansible_example.pem.pub
                      comment: ansible_example
            groups_list:
              - name: example_group1
              - name: example_group2

Security
--------

### Store secrets in Ansible Vault

Never store user passwords, password hashes or SSH private keys in
plaintext. Keep them only in ansible-vault encrypted files or in an
external secrets manager (e.g., HashiCorp Vault, AWS Secrets
Manager) and reference them via variables.

Split variables into a `vars` file (plain, with Jinja2 references)
and a `vault` file (encrypted, with `vault_`-prefixed variables)
inside a `group_vars/<group>/` directory:

```yaml
# group_vars/example_project/vars
users_list:
  - name: ansible_example
    password_hash: "{{ vault_example_user_password_hash }}"
```

```yaml
# group_vars/example_project/vault
vault_example_user_password_hash: $6$rounds=100000$examplehash$
```

Encrypt the vault file:

```bash
ansible-vault encrypt group_vars/example_project/vault
```

Alternatively, encrypt a single variable inline with
`ansible-vault encrypt_string` and keep the resulting `!vault`
block directly in the `vars` file.

### Use pre-hashed passwords

Prefer `password_hash` over the plaintext `password` parameter in
`users_list` entries, so that even decrypted variable files do not
expose usable credentials. The hash is passed *as is* to the
`ansible.builtin.user` module and must be in a format supported by
the target system `crypt(3)` implementation (e.g., `sha512` or
`yescrypt`):

```yaml
users_list:
  - name: ansible_example
    password_hash: "{{ vault_example_user_password_hash }}"
```

Generate a hash on the control machine, for example:

```bash
mkpasswd --method=sha-512
```

### Restrict SSH keys with key_options

Apply the most restrictive set of SSH key options that still allows
the required usage via the `key_options` parameter of every key in
`users_list`. The value is a comma-separated option list passed to
the `ansible.posix.authorized_key` module:

```yaml
users_list:
  - name: ansible_example
    ssh:
      keys:
        - pub: /path/to/existen/ssh/key/ansible_example.pem.pub
          comment: ansible_example
          key_options: 'from="203.0.113.10/32",no-port-forwarding,no-agent-forwarding,no-X11-forwarding'
```

### Offboarding (access revocation)

To revoke access for a departing user, update `users_list` and
re-run the role:

  * set `state: absent` to remove the user account; add
    `remove_home: true` to also remove the home directory;
  * alternatively, keep the account but lock it with `locked: true`
    and clear the `ssh.keys` list to revoke SSH access;
  * revoke sudo privileges by removing the user entry with
    `is_sudo: true` (or the whole user) from `users_list`;
  * rotate all shared secrets (passwords, password hashes, SSH
    keys) that the user had access to.

### Additional warnings

  * `no_pwd_sudo: true` grants NOPASSWD sudo privileges, which
    permanently bypasses authentication. Enable it only when truly
    necessary and only for a limited set of commands. In general,
    keep `no_pwd_sudo: false`.

License
-------

Apache 2.0
