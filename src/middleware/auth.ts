import 'dotenv/config';
import type { Request, Response, NextFunction } from 'express';
import jwt from 'jsonwebtoken';

const JWT_SECRET = process.env.JWT_SECRET;
if (!JWT_SECRET || JWT_SECRET.length < 32) {
  throw new Error('Falta JWT_SECRET en el .env (mínimo 32 caracteres)');
}

// el emisor y la audiencia se verifican: un token de otro sistema no sirve acá
const OPCIONES = { issuer: 'api-distribuidora', audience: 'api-distribuidora' };

export type Rol = 'admin' | 'empleado';

// para poder usar req.usuario en los controladores
declare global {
  namespace Express {
    interface Request {
      usuario?: { id: number; rol: Rol; idEmpleado: number | null };
    }
  }
}

// emp: el empleado vinculado a la cuenta (para que cada empleado cargue pedidos a su nombre)
export const emitirToken = (usuario: { id: number; rol: Rol; id_empleado: number | null }) =>
  jwt.sign({ rol: usuario.rol, emp: usuario.id_empleado }, JWT_SECRET, {
    ...OPCIONES,
    algorithm: 'HS256',
    subject: String(usuario.id),
    expiresIn: '1h'
  });

// ruta privada: exige "Authorization: Bearer <token>"
export const autenticar = (req: Request, res: Response, next: NextFunction) => {
  const encabezado = req.headers.authorization;
  if (!encabezado || !encabezado.startsWith('Bearer ')) {
    return res.status(401).json({ error: 'Se requiere un token de acceso' });
  }

  try {
    const claims = jwt.verify(encabezado.slice('Bearer '.length), JWT_SECRET, {
      ...OPCIONES,
      algorithms: ['HS256'] // no se acepta el alg que diga el token
    }) as jwt.JwtPayload;
    req.usuario = { id: Number(claims.sub), rol: claims.rol, idEmpleado: claims.emp ?? null };
    next();
  } catch {
    res.status(401).json({ error: 'Token inválido o expirado' });
  }
};

// autorización por rol (va después de autenticar)
export const permitirRoles = (...roles: Rol[]) => (req: Request, res: Response, next: NextFunction) => {
  if (!req.usuario) return res.status(401).json({ error: 'No autenticado' });
  if (!roles.includes(req.usuario.rol)) return res.status(403).json({ error: 'Acceso denegado' });
  next();
};

// cualquier usuario logueado consulta; solo el admin crea, modifica o borra
export const soloAdminModifica = (req: Request, res: Response, next: NextFunction) =>
  req.method === 'GET' ? next() : permitirRoles('admin')(req, res, next);
