import express from 'express';
import { checkSchema } from 'express-validator';
import authControllers from '../controllers/authControllers.js';
import { loginValidationSchema, registroValidationSchema } from '../utils/authValidationSchema.js';
import { validaDatos } from '../middleware/validaDatos.js';
import { autenticar, permitirRoles } from '../middleware/auth.js';

const router = express.Router();

// pública
router.post('/login', checkSchema(loginValidationSchema, ['body']), validaDatos, authControllers.login);

// privadas
router.get('/perfil', autenticar, authControllers.perfil);
router.post('/registro', autenticar, permitirRoles('admin'), checkSchema(registroValidationSchema, ['body']), validaDatos, authControllers.registro);

export default router;
