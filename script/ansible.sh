#!/usr/bin/env bash
# 
# Configures this machine as the Ansible control node
# 
set -xeu

# Install Ansible
apt-get update
apt-get install -y ansible ansible-lint whois

#
# Copy Vagrant private keys to reach the managed VMs
#
# To avoid Windows permission issues, instead of using the private keys
# shared under /vagrant/.vagrant/... we copy them into the `ansible` VM
# and set the proper permissions
# 
mkdir -p ./private_keys/{dns,negocio}
cp -vf /vagrant/.vagrant/machines/dns/virtualbox/private_key ./private_keys/dns.key.rsa
cp -vf /vagrant/.vagrant/machines/negocio/virtualbox/private_key ./private_keys/negocio.key.rsa
chown vagrant:vagrant ./private_keys/*
chmod 600 ./private_keys/*

# Copy Ansible configuration and playbooks

cp -vf /vagrant/ansible.cfg .
chown vagrant:vagrant ./ansible.cfg

cp -vf /vagrant/inventory.yml .
chown vagrant:vagrant ./inventory.yml
cp -vf /vagrant/requirements.yml .
chown vagrant:vagrant ./requirements.yml
cp -vrf /vagrant/dns .
chown -R vagrant:vagrant ./dns

cp -vrf /vagrant/web .
chown -R vagrant:vagrant ./web

cp -vrf /vagrant/ftp .
chown -R vagrant:vagrant ./ftp

# Copy the Ansible Vault password
cp -vf /vagrant/vault_pass.txt ./.vault_pass.txt
chmod 600 ./.vault_pass.txt

# Install Ansible collections
ansible-galaxy collection install -r requirements.yml

# Provision with Ansible
ansible-playbook dns/dns.yml
ansible-playbook web/web.yml
ansible-playbook ftp/ftp.yml --vault-password-file ./.vault_pass.txt