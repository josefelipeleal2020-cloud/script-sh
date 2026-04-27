#!/bin/bash

# 🔍 Explicación paso a paso

# Crea un usuario con directorio home y shell bash
# Usa useradd -m -s /bin/bash para asegurar que el usuario tenga entorno funcional.

# Agrega el usuario al grupo sudo
# Esto le permite ejecutar comandos administrativos.

# Crea .ssh/authorized_keys
# Se asegura de que existan los permisos correctos (700 para .ssh y 600 para authorized_keys).

# Configura el servidor SSH
# Se habilita la autenticación por clave pública y se desactiva el acceso por contraseña (opcional).

# (Opcional) Permite sudo sin contraseña
# Puedes descomentar esa parte si deseas que el usuario no tenga que ingresar su contraseña para ejecutar comandos sudo.

# Script para crear un usuario administrador con acceso por clave pública SSH

# === Variables de configuración ===
USUARIO="josefelipe" # Cambia el nombre de usuario si lo deseas
CLAVE_PUBLICA="ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIPEJH43nphJe19C94zBdsMFLZFP19g2+Vhulg3cvMjvT usuario@IT-Sistemas"
CONTRASENA="Temporal123" # Contraseña temporal que el usuario deberá cambiar


# === Crear el usuario ===
echo "Creando usuario '$USUARIO'..."
useradd -m -s /bin/bash "$USUARIO"
echo "$USUARIO:$CONTRASENA" | chpasswd


# === Forzar cambio de contraseña al primer inicio de sesión ===
chage -d 0 "$USUARIO"


# === Agregar al grupo sudo ===
echo "Otorgando permisos de administrador (sudo)..."
usermod -aG sudo "$USUARIO"


# === Crear carpeta .ssh y establecer permisos ===
echo "Configurando acceso SSH..."
mkdir -p /home/"$USUARIO"/.ssh
echo "$CLAVE_PUBLICA" > /home/"$USUARIO"/.ssh/authorized_keys
chmod 700 /home/"$USUARIO"/.ssh
chmod 600 /home/"$USUARIO"/.ssh/authorized_keys
chown -R "$USUARIO":"$USUARIO" /home/"$USUARIO"/.ssh


# === Configurar SSH ===
sed -i 's/^#PubkeyAuthentication yes/PubkeyAuthentication yes/' /etc/ssh/sshd_config
sed -i 's/^#PasswordAuthentication yes/PasswordAuthentication yes/' /etc/ssh/sshd_config
systemctl restart ssh


# === (Opcional) Permitir sudo sin contraseña ===
# echo "$USUARIO ALL=(ALL) NOPASSWD:ALL" > /etc/sudoers.d/$USUARIO
# chmod 440 /etc/sudoers.d/$USUARIO


echo "✅ Usuario '$USUARIO' creado con contraseña temporal y acceso SSH."
echo "➡️ Contraseña temporal: $CONTRASENA"
echo "⚠️ El usuario deberá cambiar la contraseña en el primer inicio de sesión."