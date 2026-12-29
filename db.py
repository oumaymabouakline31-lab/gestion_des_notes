import mysql.connector
from mysql.connector import Error

def get_connection(user, password):
    try:
        conn = mysql.connector.connect(
            host="localhost",
            port=3306,
            user=user,
            password=password,
            database="gestion_notes_ensao"
        )
        return conn
    except Error as e:
        print(f"Erreur de connexion MySQL : {e}")
        return None
