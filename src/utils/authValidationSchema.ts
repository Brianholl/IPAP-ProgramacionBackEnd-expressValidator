import type { Schema } from 'express-validator';

export const loginValidationSchema: Schema = {
  email: {
    isEmail: { errorMessage: 'El formato del email no es válido' },
    trim: true,
    toLowerCase: true
  },
  password: {
    isString: { errorMessage: 'La contraseña debe ser texto' },
    notEmpty: { errorMessage: 'La contraseña no puede estar vacía' }
  }
};

export const registroValidationSchema: Schema = {
  email: {
    isEmail: { errorMessage: 'El formato del email no es válido' },
    isLength: { options: { max: 100 }, errorMessage: 'El email puede tener hasta 100 caracteres' },
    trim: true,
    toLowerCase: true
  },
  password: {
    isString: { errorMessage: 'La contraseña debe ser texto' },
    // bcrypt solo usa los primeros 72 bytes
    isLength: { options: { min: 8, max: 72 }, errorMessage: 'La contraseña debe tener entre 8 y 72 caracteres' }
  },
  rol: {
    optional: true,
    isIn: { options: [['admin', 'empleado']], errorMessage: 'El rol debe ser admin o empleado' }
  },
  id_empleado: {
    optional: true,
    isInt: { options: { min: 1 }, errorMessage: 'El id del empleado debe ser un entero positivo' },
    toInt: true
  }
};
