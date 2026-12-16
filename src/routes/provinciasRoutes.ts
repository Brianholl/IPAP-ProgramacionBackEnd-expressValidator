import express from 'express';
import provinciasControllers from '../controllers/provinciasControllers.js';

// solo lectura: las 24 jurisdicciones se cargan con la migración
const router = express.Router();

router.get('/', provinciasControllers.consultar);

export default router;
