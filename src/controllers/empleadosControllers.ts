import type { Request, Response, NextFunction } from 'express';
import EmpleadosModel from '../models/empleadosModels.js';
import { ErrorHttp } from '../middleware/errores.js';
import { leerId, exigirCampos, tomarCampos, camposParciales } from '../utils/validaciones.js';
import { verInactivos } from '../utils/estado.js';
import { convertirFechas } from '../utils/fechas.js';

const CAMPOS = ['nombre', 'apellido', 'dni', 'cargo', 'email', 'telefono', 'fecha_ingreso', 'fecha_nacimiento'];

// prisma necesita las fechas como Date
const convertirFecha = (datos: any) => convertirFechas(datos, ['fecha_ingreso', 'fecha_nacimiento']);

class EmpleadosController {
  async consultar(req: Request, res: Response, next: NextFunction) {
    try {
      res.status(200).json(await EmpleadosModel.obtenerTodos({ cargo: req.query.cargo as string | undefined, incluirInactivos: verInactivos(req) }));
    } catch (err) {
      next(err);
    }
  }

  async estadisticas(req: Request, res: Response, next: NextFunction) {
    try {
      res.status(200).json(await EmpleadosModel.obtenerEstadisticasVentas());
    } catch (err) {
      next(err);
    }
  }

  async consultarDetalle(req: Request, res: Response, next: NextFunction) {
    try {
      const dato = await EmpleadosModel.obtenerPorId(leerId(req.params.id));
      if (!dato) throw new ErrorHttp(404, 'Empleado no encontrado');
      res.status(200).json(dato);
    } catch (err) {
      next(err);
    }
  }

  async ingresar(req: Request, res: Response, next: NextFunction) {
    try {
      exigirCampos(req.body, CAMPOS);
      const nuevo = await EmpleadosModel.crear(convertirFecha(tomarCampos(req.body, CAMPOS)));
      res.status(201).json({ mensaje: 'Empleado creado con éxito', dato: nuevo });
    } catch (err) {
      next(err);
    }
  }

  async actualizar(req: Request, res: Response, next: NextFunction) {
    try {
      exigirCampos(req.body, CAMPOS);
      const dato = await EmpleadosModel.actualizar(leerId(req.params.id), convertirFecha(tomarCampos(req.body, CAMPOS)));
      res.status(200).json({ mensaje: 'Empleado actualizado con éxito', dato });
    } catch (err) {
      next(err);
    }
  }

  async actualizarParcial(req: Request, res: Response, next: NextFunction) {
    try {
      const dato = await EmpleadosModel.actualizar(leerId(req.params.id), convertirFecha(camposParciales(req.body, CAMPOS)));
      res.status(200).json({ mensaje: 'Empleado actualizado con éxito', dato });
    } catch (err) {
      next(err);
    }
  }

  // GET /empleados/:id/historial
  async historial(req: Request, res: Response, next: NextFunction) {
    try {
      const id = leerId(req.params.id);
      // autorización por recurso: el admin ve cualquiera, el empleado solo el suyo
      if (req.usuario?.rol === 'empleado' && req.usuario.idEmpleado !== id) {
        throw new ErrorHttp(403, 'Solo podés ver tu propio historial');
      }
      const historial = await EmpleadosModel.obtenerHistorial(id);
      if (!historial) throw new ErrorHttp(404, 'Empleado no encontrado');
      res.status(200).json(historial);
    } catch (err) {
      next(err);
    }
  }

  async eliminar(req: Request, res: Response, next: NextFunction) {
    try {
      await EmpleadosModel.eliminar(leerId(req.params.id));
      res.status(200).json({ mensaje: 'Empleado eliminado con éxito' });
    } catch (err) {
      next(err);
    }
  }
}

export default new EmpleadosController();
