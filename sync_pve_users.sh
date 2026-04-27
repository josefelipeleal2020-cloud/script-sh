#!/bin/bash
# Script para sincronizar usuarios de Proxmox (no root) en el nodo local
# y configurar sus claves SSH de forma interactiva.

echo "=== Sincronización de usuarios PVE con el nodo local ==="

# Obtener lista de usuarios PAM de Proxmox que no sean root
PVE_USERS=$(pveum user list | awk '/@pam/ && $1 !~ /root@pam/ {print $1}' | cut -d'@' -f1)

if [ -z "$PVE_USERS" ]; then
  echo "⚠️ No se encontraron usuarios PAM distintos de root en Proxmox."
  exit 0
fi

for USUARIO in $PVE_USERS; do
  echo "----------------------------------------"
  echo "🧩 Usuario detectado en Proxmox: $USUARIO"
  
  # Verificar si existe en el sistema local
  if id "$USUARIO" &>/dev/null; then
    echo "✅ El usuario '$USUARIO' ya existe en el sistema."
    read -p "¿Deseas actualizar su clave SSH? (s/n): " OPCION
    if [[ "$OPCION" =~ ^[sS]$ ]]; then
      read -p "Introduce la nueva clave pública SSH: " CLAVE_PUBLICA
      mkdir -p /home/"$USUARIO"/.ssh
      echo "$CLAVE_PUBLICA" > /home/"$USUARIO"/.ssh/authorized_keys
      chmod 700 /home/"$USUARIO"/.ssh
      chmod 600 /home/"$USUARIO"/.ssh/authorized_keys
      chown -R "$USUARIO":"$USUARIO" /home/"$USUARIO"/.ssh
      echo "🔑 Clave SSH actualizada para '$USUARIO'."
    else
      echo "⏩ Se mantiene la clave SSH actual para '$USUARIO'."
    fi
  else
    echo "⚙️ El usuario '$USUARIO' no existe en el nodo. Creándolo..."
    useradd -m -s /bin/bash "$USUARIO"
    usermod -aG sudo "$USUARIO"
    echo "$USUARIO:$CONTRASENA" | chpasswd
    # === Forzar cambio de contraseña al primer inicio de sesión ===
    chage -d 0 "$USUARIO"
    read -p "Introduce la clave pública SSH para '$USUARIO': " CLAVE_PUBLICA
    mkdir -p /home/"$USUARIO"/.ssh
    echo "$CLAVE_PUBLICA" > /home/"$USUARIO"/.ssh/authorized_keys
    chmod 700 /home/"$USUARIO"/.ssh
    chmod 600 /home/"$USUARIO"/.ssh/authorized_keys
    chown -R "$USUARIO":"$USUARIO" /home/"$USUARIO"/.ssh
    echo "✅ Usuario '$USUARIO' creado con acceso SSH configurado."
  fi
done

# Asegurar que SSH usa autenticación por clave pública
sed -i 's/^#\?PubkeyAuthentication.*/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' /etc/ssh/sshd_config
systemctl restart ssh || systemctl restart sshd

echo "------------------------------------------------"
echo "🎯 Sincronización completada correctamente."
echo "Todos los usuarios PAM (no root) del cluster PVE fueron revisados."
