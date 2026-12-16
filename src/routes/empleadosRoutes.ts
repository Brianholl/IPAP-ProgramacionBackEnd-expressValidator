import express from 'express';
import empleadosControllers from '../controllers/empleadosControllers.js';
import { checkSchema } from 'express-validator';
import { empleadoValidationSchema, empleadoPatchValidationSchema } from '../utils/empleadosValidationSchema.js';
import { validaDatos } from '../middleware/validaDatos.js';
import { estadoValidationSchema, cambiarEstado } from '../utils/estado.js';
import EmpleadosModel from '../models/empleadosModels.js';

const router = express.Router();

router.get('/', empleadosControllers.consultar);
router.post('/', checkSchema(empleadoValidationSchema, ['body']), validaDatos, empleadosControllers.ingresar);

// tiene que ir antes de /:id
router.get('/estadisticas/resumen', empleadosControllers.estadisticas);
router.get('/:id/historial', empleadosControllers.historial);
// inactivar en vez de borrar: el empleado tiene pedidos y su cuenta deja de poder entrar
router.patch('/:id/estado', checkSchema(estadoValidationSchema, ['body']), validaDatos, cambiarEstado('Empleado', EmpleadosModel.actualizar));

router.route('/:id')
  .get(empleadosControllers.consultarDetalle)
  .put(checkSchema(empleadoValidationSchema, ['body']), validaDatos, empleadosControllers.actualizar)
  .patch(checkSchema(empleadoPatchValidationSchema, ['body']), validaDatos, empleadosControllers.actualizarParcial)
  .delete(empleadosControllers.eliminar);

export default router;
