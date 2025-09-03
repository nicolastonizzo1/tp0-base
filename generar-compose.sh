#!/bin/bash

# Script para generar un archivo de Docker Compose con una cantidad configurable de clientes
# Uso: ./generar-compose.sh <archivo_salida> <cantidad_clientes>

ARCHIVO_SALIDA="$1"
CANTIDAD_CLIENTES="$2"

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
    networks:
      - testing_net
    volumes:
      - ./server/config.ini:/config.ini

EOF

for i in $(seq 1 $CANTIDAD_CLIENTES); do
    cat >> "$ARCHIVO_SALIDA" << EOF
  client$i:
    container_name: client$i
    image: client:latest
    entrypoint: /client
    environment:
      - CLI_ID=1
    networks:
      - testing_net
    volumes:
      - ./client/config.yaml:/config.yaml
    depends_on:
      - server

EOF
done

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
