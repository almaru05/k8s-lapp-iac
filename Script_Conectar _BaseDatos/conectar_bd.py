#!/usr/bin/env python3
# -*- coding: utf-8 -*-
import psycopg2
import sys
from psycopg2 import sql
from psycopg2.extras import RealDictCursor
import logging

# Configurar logging básico
logging.basicConfig(
    level=logging.INFO,
    format='%(asctime)s - %(levelname)s - %(message)s',
    handlers=[
        logging.FileHandler("transferencia_productos.log"),
        logging.StreamHandler()
    ]
)

# Configuración de la base de datos de origen
DB_ORIGEN = {
    "host": "192.168.1.205",
    "database": "ENTORNO_LAPP",
    "user": "web",
    "password": "<WEB_USER_PASSWORD>",
    "port": 30543
}

# Configuración de la base de datos de destino
DB_DESTINO = {
    "host": "pg-2b4d9f12-cintacreo-3caa.b.aivencloud.com",
    "database": "entorno_lapp",
    "user": "avnadmin",
    "password": "<AVN_PASSWORD>",
    "port": 25040
}

def transferir_productos():
    """
    Transfiere solo los campos id_producto, producto y stock de los productos
    de la base de datos origen a la destino.
    """
    try:
        # Conectar a las bases de datos
        conn_origen = psycopg2.connect(**DB_ORIGEN)
        conn_destino = psycopg2.connect(**DB_DESTINO)
        
        logging.info("Conexiones establecidas con ambas bases de datos")
        
        # 1. Primero limpiar la tabla producto en la base de destino
        cursor_destino = conn_destino.cursor()
        try:
            cursor_destino.execute("DELETE FROM producto")
            conn_destino.commit()
            logging.info(f"Tabla producto limpiada en base de datos destino. Registros eliminados: {cursor_destino.rowcount}")
        except Exception as e:
            conn_destino.rollback()
            logging.error(f"Error al limpiar tabla producto: {e}")
            raise
        
        # 2. Obtener solo los campos específicos de los productos de la base de origen
        cursor_origen = conn_origen.cursor(cursor_factory=RealDictCursor)
        try:
            cursor_origen.execute("SELECT id_producto, producto, stock FROM producto")
            productos = cursor_origen.fetchall()
            logging.info(f"Se obtuvieron {len(productos)} productos de la base de datos origen")
        except Exception as e:
            logging.error(f"Error al obtener productos: {e}")
            raise
        
        # 3. Si no hay productos, terminar
        if not productos:
            logging.info("No hay productos para transferir")
            return 0
        
        # 4. Insertar productos en la base de destino, solo los campos específicos
        productos_insertados = 0
        errores = 0
        
        for producto in productos:
            try:
                cursor_destino.execute(
                    "INSERT INTO producto (id_producto, producto, stock) VALUES (%s, %s, %s)",
                    (producto["id_producto"], producto["producto"], producto["stock"])
                )
                productos_insertados += 1
                
            except Exception as e:
                errores += 1
                logging.error(f"Error al insertar producto {producto.get('id_producto', 'desconocido')}: {e}")
                # Continuar con el siguiente producto en caso de error
        
        # Confirmar todas las inserciones
        conn_destino.commit()
        
        # Reporte final
        logging.info(f"Transferencia completada:")
        logging.info(f"  - Productos transferidos exitosamente: {productos_insertados}")
        logging.info(f"  - Errores: {errores}")
        
        return productos_insertados
    
    except Exception as e:
        logging.error(f"Error general durante la transferencia: {e}")
        return 0
    
    finally:
        # Cerrar todas las conexiones
        if 'conn_origen' in locals() and conn_origen:
            conn_origen.close()
        if 'conn_destino' in locals() and conn_destino:
            conn_destino.close()
        logging.info("Conexiones cerradas")

if __name__ == "__main__":
    try:
        logging.info("Iniciando transferencia de productos")
        productos_transferidos = transferir_productos()
        logging.info(f"Proceso completado. Total de productos transferidos: {productos_transferidos}")
        sys.exit(0)
    except Exception as e:
        logging.critical(f"Error fatal: {e}")
        sys.exit(1)