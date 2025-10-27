# app/routes.py

from flask import Blueprint, render_template, request, redirect, url_for, flash
from flask_login import login_user, logout_user, login_required, current_user
from app.config import get_db_connection
from app.models.gestion import Usuario

routes_bp = Blueprint('routes', __name__)

# === HOME ===
@routes_bp.route('/')
def home():
    return render_template('home.html')

# === LOGIN ===
@routes_bp.route('/iniciosession', methods=['GET', 'POST'])
def iniciosession():
    if request.method == 'POST':
        correo = request.form.get('email')
        contrasena = request.form.get('password')

        if not correo or not contrasena:
            flash('Debe ingresar correo y contraseña', 'warning')
            return redirect(url_for('routes.iniciosession'))

        conn = get_db_connection()
        cur = conn.cursor()
        cur.execute("""
            SELECT id, nombre, correo, contrasena, rol_id, activo
            FROM helpdesk.usuario
            WHERE correo = %s AND contrasena = %s
        """, (correo, contrasena))
        user = cur.fetchone()
        cur.close()
        conn.close()

        if not user:
            flash('Credenciales incorrectas.', 'danger')
            return redirect(url_for('routes.iniciosession'))

        usuario = Usuario(
            id=user[0],
            nombre=user[1],
            correo=user[2],
            contrasena=user[3],
            rol_id=user[4],
            activo=user[5]
        )

        if usuario.activo != 1:
            flash('Cuenta inactiva. Contacte al administrador.', 'danger')
            return redirect(url_for('routes.iniciosession'))

        login_user(usuario)
        flash(f'Bienvenido, {usuario.nombre}', 'success')

        return redirect(url_for('routes.dashboard_index'))

    return render_template('iniciosession.html')

# === DASHBOARD ===
@routes_bp.route('/index')
@login_required
def dashboard_index():
    role_templates = {
        1: 'dashboards/admin_dashboard.html',
        2: 'dashboards/jefatura_dashboard.html',
        3: 'dashboards/soporte_dashboard.html',
        4: 'dashboards/docente_dashboard.html'
    }

    # Obtiene la vista correspondiente al rol del usuario
    dashboard_view = role_templates.get(current_user.rol_id, 'partials/403.html')

    return render_template('index.html', dashboard=dashboard_view)


# === LOGOUT ===
@routes_bp.route('/logout')
@login_required
def logout():
    logout_user()
    flash('Sesión cerrada correctamente.', 'info')
    return redirect(url_for('routes.home'))