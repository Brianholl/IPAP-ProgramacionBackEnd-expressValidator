import express from 'express';
import companiasEnvioControllers from '../controllers/companiasEnvioControllers.js';
import { checkSchema } from 'express-validator';
import { companiaEnvioValidationSchema, companiaEnvioPatchValidationSchema, coberturaValidationSchema } from '../utils/companiasEnvioValidationSchema.js';
import { validaDatos } from '../middleware/validaDatos.js';
import { estadoValidationSchema, cambiarEstado } from '../utils/estado.js';
import CompaniasEnvioModel from '../models/companiasEnvioModels.js';

const router = express.Router();

router.get('/', companiasEnvioControllers.consultar);
router.post('/', checkSchema(companiaEnvioValidationSchema, ['body']), validaDatos, companiasEnvioControllers.ingresar);

// tiene que ir antes de /:id
router.get('/estadisticas/resumen', companiasEnvioControllers.estadisticas);
router.put('/:id/cobertura', checkSchema(coberturaValidationSchema, ['body']), validaDatos, companiasEnvioControllers.cobertura);
router.patch('/:id/estado', checkSchema(estadoValidationSchema, ['body']), validaDatos, cambiarEstado('Compañía de envío', CompaniasEnvioModel.actualizar));

router.route('/:id')
  .get(companiasEnvioControllers.consultarDetalle)
  .put(checkSchema(companiaEnvioValidationSchema, ['body']), validaDatos, companiasEnvioControllers.actualizar)
  .patch(checkSchema(companiaEnvioPatchValidationSchema, ['body']), validaDatos, companiasEnvioControllers.actualizarParcial)
  .delete(companiasEnvioControllers.eliminar);

export default router;
