#!/bin/bash
# Script para eliminar un usuario administrador y sus accesos SSH, con registro en log

# === Variables de configuración ===
USUARIO="josefelipe"  # Nombre del usuario a eliminar
LOGFILE="/var/log/usuarios_eliminados.log"

# === Función de log ===
log() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" | tee -a "$LOGFILE"
}

# === Verificar existencia del usuario ===
if id "$USUARIO" &>/dev/null; then
    log "Iniciando eliminación del usuario '$USUARIO'..."

    # Eliminar clave pública SSH
    if [ -d "/home/$USUARIO/.ssh" ]; then
        rm -rf /home/"$USUARIO"/.ssh
        log "Eliminadas claves SSH de /home/$USUARIO/.ssh"
    else
        log "No se encontraron claves SSH para $USUARIO."
    fi

    # Eliminar archivo sudoers si existe
    if [ -f "/etc/sudoers.d/$USUARIO" ]; then
        rm -f /etc/sudoers.d/"$USUARIO"
        log "Eliminada configuración sudo personalizada de /etc/sudoers.d/$USUARIO"
    fi

    # Eliminar usuario y su directorio home
    userdel -r "$USUARIO" && log "Usuario '$USUARIO' y su directorio home eliminados."

    # Limpiar referencias en sshd_config
    if grep -q "$USUARIO" /etc/ssh/sshd_config; then
        sed -i "/$USUARIO/d" /etc/ssh/sshd_config
        log "Limpias referencias de '$USUARIO' en /etc/ssh/sshd_config"
    fi

    # Reiniciar SSH
    if systemctl restart ssh 2>/dev/null || service ssh restart 2>/dev/null; then
        log "Servicio SSH reiniciado correctamente."
    else
        log "⚠️ No se pudo reiniciar el servicio SSH."
    fi

    log "✅ Eliminación del usuario '$USUARIO' completada exitosamente."
else
    log "⚠️ El usuario '$USUARIO' no existe en el sistema."
fi
