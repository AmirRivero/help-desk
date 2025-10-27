# app/__init__.py

from flask import Flask
from flask_login import LoginManager
from flask_session import Session
from app.config import get_db_connection
from app.models.gestion import Usuario

login_manager = LoginManager()

def create_app():
    app = Flask(__name__)

    # Configuración general
    app.config['SECRET_KEY'] = 'helpdesk-secret-key-2025'
    app.config['DEBUG'] = True
    app.config['TEMPLATES_AUTO_RELOAD'] = True
    app.config['SESSION_PERMANENT'] = False
    app.config['SESSION_TYPE'] = 'filesystem'
    app.config['SESSION_FILE_DIR'] = 'flask_session'

    # Inicializar sesión y login
    Session(app)
    login_manager.init_app(app)
    login_manager.login_view = 'routes_bp.iniciosession'
    login_manager.login_message_category = 'info'

    # Registrar rutas
    from app.routes import routes_bp
    app.register_blueprint(routes_bp)

    return app


@login_manager.user_loader
def load_user(user_id):
    conn = None
    cur = None
    try:
        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("""
            SELECT id, nombre, correo, contrasena, rol_id, activo
            FROM helpdesk.usuario
            WHERE id = %s
        """, (user_id,))
        user_data = cur.fetchone()
        if user_data:
            return Usuario(
                id=user_data[0],
                nombre=user_data[1],
                correo=user_data[2],
                contrasena=user_data[3],
                rol_id=user_data[4],
                activo=user_data[5]
            )
    except Exception as e:
        print(f"Error al cargar usuario: {e}")
    finally:
        if cur: cur.close()
        if conn: conn.close()
    return None
