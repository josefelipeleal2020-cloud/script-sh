#!/bin/sh
# Script sencillo para habilitar acceso SSH por authorized_keys y root login

# === Variables con las claves públicas ===
#authorized_key_jose
authorized_key_jose="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPEJH43nphJe19C94zBdsMFLZFP19g2+Vhulg3cvMjvT usuario@IT-Sistemas"

#authorized_key_emanuel
authorized_key_emanuel="ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDAjag73LyaeP4NgVPYckvl7EM8rQ3uP1k3gK583CMEjB2WrpKyPI/urQtgMks1wrxEmfL9dVGALbC27Iu>"

# === Escribir claves públicas ===
{
  echo "#authorized_key_jose"
  echo "$authorized_key_jose"
  echo "#authorized_key_emanuel"
  echo "$authorized_key_emanuel"
} > /root/.ssh/authorized_keys

chmod 600 /root/.ssh/authorized_keys

# === Editar configuración de SSH ===
sed -i 's/^#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's|^#AuthorizedKeysFile\s\+\.ssh/authorized_keys .*|AuthorizedKeysFile .ssh/authorized_keys .ssh/authorized_keys2|' /etc/ssh/sshd_config

# === Reiniciar servicio SSH ===
service ssh restart 2>/dev/null || service sshd restart 2>/dev/null

echo "✅ SSH configurado. Puedes acceder con tu clave pública como root."
