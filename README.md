gudron.os_users
===============

Ansible meta-role for manage operation system users/groups. users, users shells

Role Variables
--------------

### General variables

  * `users_list_params: list`
    List of users parameters. Like `name`, `shell`, `password` and etc.

    Supported parameters: [defaults/main.yml](defaults/main.yml).

    This values passed *as is* to `gudron.os_users_manager` role. 
    
    For getting more information about user variables check [gudron.os_users_manager](https://github.com/gudron/gudron.os_users_manager/blob/master/README.md) role documentation.

  * `groups_list_params: list`
    List of groups parameters.

  Supported parameters: [defaults/main.yml](defaults/main.yml).


Dependencies
------------

  * gudron.os_users_manager - [Role for manage operation system users and groups](https://github.com/gudron/gudron.os_users_manager)
  * gudron.shells - [Roles for install shells](https://github.com/gudron/gudron.shells)
  * gudron.shells_preparer - [Role for preprare user shell environment](https://github.com/gudron/gudron.shells_preparer)
  * gudron.sudo - [Role for install sudo package and manage sudo privelegies](https://github.com/gudron/gudron.sudo)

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
            users_list_params:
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
            groups_list_params:
              - name: example_group1
              - name: example_group2

Security warnings
-----------------

  * Never store user passwords in plaintext. Keep them only in
    ansible-vault encrypted files or in an external secrets manager
    (e.g., HashiCorp Vault, AWS Secrets Manager) and reference them
    via variables.
  * `no_pwd_sudo: true` grants NOPASSWD sudo privileges, which
    permanently bypasses authentication. Enable it only when truly
    necessary and only for a limited set of commands. In general,
    keep `no_pwd_sudo: false`.

Storing passwords with ansible-vault
------------------------------------

Split variables into a `vars` file (plain, with Jinja2 references)
and a `vault` file (encrypted, with `vault_`-prefixed variables)
inside a `group_vars/<group>/` directory:

```yaml
# group_vars/example_project/vars
users_list_params:
  - name: ansible_example
    password: "{{ vault_example_user_password }}"
```

```yaml
# group_vars/example_project/vault
vault_example_user_password: example_password
```

Encrypt the vault file:

```bash
ansible-vault encrypt group_vars/example_project/vault
```

Alternatively, encrypt a single variable inline with
`ansible-vault encrypt_string` and keep the resulting `!vault`
block directly in the `vars` file.

License
-------

Apache 2.0
