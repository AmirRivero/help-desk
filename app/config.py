# app/config.py

import psycopg2

def get_db_connection():
    try:
        connection = psycopg2.connect(
            host='localhost',
            user='postgres',
            password='admin',      
            dbname='help_desk'     
        )

        with connection.cursor() as cursor:
            cursor.execute('SET search_path TO helpdesk;')
            connection.commit()

        print(f"DEBUG: Conectado a BD -> {connection.get_dsn_parameters().get('dbname')} | HOST={connection.get_dsn_parameters().get('host')} | USER={connection.get_dsn_parameters().get('user')}")
        return connection

    except psycopg2.OperationalError as e:
        print(f"DEBUG: Error de conexión a la base de datos: {e}")
        return None

    except Exception as ex:
        print(f"DEBUG: Error inesperado al conectar a la base de datos: {ex}")
        return None