import type { Request, Response, NextFunction } from 'express';
import bcrypt from 'bcrypt';
import UsuariosModel from '../models/usuariosModels.js';
import { emitirToken } from '../middleware/auth.js';
import { ErrorHttp } from '../middleware/errores.js';

const RONDAS_BCRYPT = 12;

// si el email no existe igual se corre bcrypt, así la respuesta tarda lo mismo
// y no se puede averiguar qué emails tienen cuenta
const HASH_FALSO = '$2b$12$essydd11LqmB/EG8r7jKKONZ2ouGCPIf/eRqioC.5wonwX1P0WvZ.';

class AuthController {
  async login(req: Request, res: Response, next: NextFunction) {
    try {
      const { email, password } = req.body;
      const usuario = await UsuariosModel.obtenerPorEmail(email);
      const coincide = await bcrypt.compare(password, usuario?.password_hash ?? HASH_FALSO);
      if (!usuario || !coincide) throw new ErrorHttp(401, 'Credenciales inválidas');
      // el empleado inactivo no entra (se chequea después de la contraseña, así no se revela nada)
      if (usuario.empleado && !usuario.empleado.activo) throw new ErrorHttp(403, 'La cuenta está inactiva');

      res.status(200).json({ token: emitirToken(usuario), rol: usuario.rol });
    } catch (err) {
      next(err);
    }
  }

  async registro(req: Request, res: Response, next: NextFunction) {
    try {
      const { email, password, rol, id_empleado } = req.body;
      const password_hash = await bcrypt.hash(password, RONDAS_BCRYPT);
      // id_empleado inexistente -> FK (400); ya vinculado a otra cuenta -> único (400)
      const nuevo = await UsuariosModel.crear({ email, password_hash, rol, id_empleado });
      res.status(201).json({ mensaje: 'Usuario creado con éxito', dato: nuevo });
    } catch (err) {
      next(err);
    }
  }

  async perfil(req: Request, res: Response, next: NextFunction) {
    try {
      const usuario = await UsuariosModel.obtenerPorId(req.usuario!.id);
      if (!usuario) throw new ErrorHttp(404, 'Usuario no encontrado');
      res.status(200).json(usuario);
    } catch (err) {
      next(err);
    }
  }
}

export default new AuthController();
