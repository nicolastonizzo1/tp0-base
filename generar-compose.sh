#!/bin/bash

# Script para generar un archivo de Docker Compose con una cantidad configurable de clientes
# Uso: ./generar-compose.sh <archivo_salida> <cantidad_clientes>

# Verificar que se proporcionen los parámetros necesarios
if [ $# -ne 2 ]; then
    echo "Error: Se requieren exactamente 2 parámetros"
    echo "Uso: $0 <archivo_salida> <cantidad_clientes>"
    echo "Ejemplo: $0 docker-compose-dev.yaml 5"
    exit 1
fi

ARCHIVO_SALIDA="$1"
CANTIDAD_CLIENTES="$2"

# Verificar que la cantidad de clientes sea un número válido
if ! [[ "$CANTIDAD_CLIENTES" =~ ^[0-9]+$ ]] || [ "$CANTIDAD_CLIENTES" -lt 1 ]; then
    echo "Error: La cantidad de clientes debe ser un número entero positivo"
    exit 1
fi

echo "Nombre del archivo de salida: $1"
echo "Cantidad de clientes: $2"

# Crear el archivo de Docker Compose
cat > "$ARCHIVO_SALIDA" << EOF
name: tp0
services:
  server:
    container_name: server
    image: server:latest
    entrypoint: python3 /main.py
    environment:
      - PYTHONUNBUFFERED=1
      - LOGGING_LEVEL=DEBUG
    networks:
      - testing_net

EOF

# Agregar los clientes dinámicamente
for i in $(seq 1 $CANTIDAD_CLIENTES); do
    cat >> "$ARCHIVO_SALIDA" << EOF
  client$i:
    container_name: client$i
    image: client:latest
    entrypoint: /client
    environment:
      - CLI_ID=$i
      - CLI_LOG_LEVEL=DEBUG
    networks:
      - testing_net
    depends_on:
      - server

EOF
done

# Agregar la configuración de red
cat >> "$ARCHIVO_SALIDA" << EOF
networks:
  testing_net:
    ipam:
      driver: default
      config:
        - subnet: 172.25.125.0/24
EOF

echo "Archivo de Docker Compose generado exitosamente: $ARCHIVO_SALIDA"
echo "Se han configurado $CANTIDAD_CLIENTES clientes"
