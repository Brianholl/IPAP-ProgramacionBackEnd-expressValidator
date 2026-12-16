import type { Schema } from 'express-validator';

// localidad, código postal y provincia: lo comparten clientes y proveedores
export const domicilioValidationSchema: Schema = {
  localidad: {
    notEmpty: { errorMessage: 'El campo localidad no puede estar vacío' },
    isString: { errorMessage: 'El campo localidad debe ser texto' },
    isLength: { options: { max: 60 }, errorMessage: 'El campo localidad puede tener hasta 60 caracteres' },
    trim: true
  },
  codigo_postal: {
    notEmpty: { errorMessage: 'El campo código postal no puede estar vacío' },
    isString: { errorMessage: 'El campo código postal debe ser texto' },
    trim: true,
    toUpperCase: true,
    // 4 dígitos (1870) o CPA de 8 caracteres (B1870ABC)
    matches: {
      options: /^(\d{4}|[A-Z]\d{4}[A-Z]{3})$/,
      errorMessage: 'El código postal debe tener 4 dígitos (1870) o formato CPA (B1870ABC)'
    }
  },
  id_provincia: {
    notEmpty: { errorMessage: 'El campo id de la provincia no puede estar vacío' },
    isInt: { options: { min: 1 }, errorMessage: 'El campo id de la provincia debe ser un entero positivo' },
    toInt: true
  }
};
