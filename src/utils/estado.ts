import type { Request, Response, NextFunction } from 'express';
import type { Schema } from 'express-validator';
import { leerId } from './validaciones.js';

// estado de visibilidad: los inactivos solo los ve el admin, y solo si los pide
export const verInactivos = (req: Request) => req.query.incluirInactivos === 'true' && req.usuario?.rol === 'admin';

export const estadoValidationSchema: Schema = {
  activo: {
    custom: { options: (valor) => typeof valor === 'boolean', errorMessage: 'activo debe ser true o false' }
  }
};

// PATCH /<recurso>/:id/estado: borrado lógico (no se pierde el historial)
export const cambiarEstado =
  (recurso: string, actualizar: (id: number, datos: { activo: boolean }) => Promise<unknown>) =>
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      const { activo } = req.body;
      const dato = await actualizar(leerId(req.params.id), { activo });
      res.status(200).json({ mensaje: `${recurso}: ${activo ? 'activo' : 'inactivo'}`, dato });
    } catch (err) {
      next(err);
    }
  };
