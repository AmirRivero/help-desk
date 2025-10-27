# app/models/gestion.py

from flask_login import UserMixin

class Usuario(UserMixin):
    def __init__(self, id, nombre, correo, contrasena, rol_id, activo):
        self.id = id
        self.nombre = nombre
        self.correo = correo
        self.contrasena = contrasena
        self.rol_id = rol_id
        self.activo = activo

    def get_id(self):
        return str(self.id)
