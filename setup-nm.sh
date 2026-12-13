#!/bin/sh
#==EJECUCION==#
if [ "$(id -u)" -ne 0 ]; then
  echo "Error: Este script debe ejecutarse con privilegios de administrador (usa sudo o doas)." >&2
  exit 1
fi

#==REPOSITORIOS-Y-OTRAS-COSAS
while true; do
  printf "¿Tienes el repositorio community en el archivo de repositories? [s/n]: "
  read -r respuesta
  case "$respuesta" in
    [sS])
      echo "Continuando con el script"
      break
      ;;
    [nN])
      echo "Agregando entonces el repo al archivo"
      if ! grep -q "community" /etc/apk/repositories 2>/dev/null; then
        cat >> /etc/apk/repositories << 'EOF'
http://dl-cdn.alpinelinux.org/alpine/v3.25/community
EOF
      fi
      break
      ;;
    *)
      echo "Entrada no válida. Escribe 's' para continuar o 'n' para agregar el repo."
      ;;
  esac
done

#==INSTALANDO-LO-NECESARIO==#
apk add dbus udev wpa_supplicant networkmanager networkmanager-tui networkmanager-cli networkmanager-wifi

#==CONFIGURANDO-SERVICIOS==#
# networkmanager
rc-update add networkmanager default

# wpa_supplicant
rc-update del wpa_supplicant boot

# dbus
rc-update add dbus default

# udev
rc-update add udev boot
setup-devd udev

#==CONFIGURANDO-ARCHIVOS-DE-CONFIG==#
# NetworkManager.conf
mkdir -p /etc/NetworkManager
touch /etc/NetworkManager/NetworkManager.conf
cat > /etc/NetworkManager/NetworkManager.conf << 'EOF'
[main]
dhcp=internal
plugins=keyfile

[device]
wifi.backend=wpa_supplicant
EOF

# interfaces
mkdir -p /etc/network
rm -f /etc/network/interfaces
touch /etc/network/interfaces
cat > /etc/network/interfaces << 'EOF'
auto lo
iface lo inet loopback
EOF
